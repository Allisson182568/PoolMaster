// OpenWeatherService.swift
import Foundation
import CoreLocation

/// Representa um snapshot de clima para uso no dashboard e no cronograma.
public struct WeatherSnapshot: Codable {
    public let temperature: Double
    public let condition: String
    public let humidity: Double
    public let description: String

    /// Probabilidade de precipitação (0.0 .. 1.0).
    /// Nota: com o endpoint "weather" usamos um atalho prático — se houver rain.1h > 0 então 1.0, senão 0.0.
    public let precipProbability: Double

    public init(temperature: Double,
                condition: String,
                humidity: Double,
                description: String,
                precipProbability: Double = 0.0) {
        self.temperature = temperature
        self.condition = condition
        self.humidity = humidity
        self.description = description
        self.precipProbability = precipProbability
    }

    /// Exibe "27º" por exemplo
    public var avgTempString: String {
        "\(Int(round(temperature)))º"
    }

    /// Texto legível da condição
    public var conditionText: String {
        description.capitalized
    }

    /// Estimativa simples da temperatura da água da piscina
    /// A água tende a ficar 2–4 °C abaixo da temperatura do ar
    public var estimatedWaterTemp: Double {
        max(0, temperature - 3.0)
    }
}

/// Serviço que busca dados de clima usando a API do OpenWeatherMap.
/// Retorna um `WeatherSnapshot` com as principais informações.
public final class OpenWeatherService {
    private let session: URLSession
    /// 🔑 Substitua pela sua chave da OpenWeather API
    private let apiKey = "C9f30f2895046c81d857bf54c34091ef"

    public init(session: URLSession = .shared) {
        self.session = session
    }

    /// Busca o clima atual para a latitude e longitude informadas.
    /// - Parameters:
    ///   - lat: Latitude
    ///   - lon: Longitude
    /// - Returns: `WeatherSnapshot` com temperatura, condição e umidade
    public func fetch(lat: Double, lon: Double) async throws -> WeatherSnapshot {
        guard !apiKey.isEmpty, apiKey != "YOUR_API_KEY_HERE" else {
            throw WeatherError.apiKeyMissing
        }

        // Endpoint: clima atual (métrica = Celsius)
        let urlString = "https://api.openweathermap.org/data/2.5/weather?lat=\(lat)&lon=\(lon)&appid=\(apiKey)&units=metric&lang=pt_br"

        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        // <<< DEBUG: imprime o JSON bruto retornado pela API (útil para verificar 401, estrutura, etc.)
        print("🌐 Dados recebidos de OpenWeather:", String(data: data, encoding: .utf8) ?? "sem dados")
        // <<< fim do debug

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            // Se quiser ver o corpo em caso de erro, já imprimimos acima
            throw WeatherError.invalidResponse
        }

        // Decodifica resposta JSON
        let decoded = try JSONDecoder().decode(OpenWeatherResponse.self, from: data)

        // Se houver volume de chuva em rain.1h, usamos precipProbability = 1.0 (chuva ocorrendo), senão 0.0
        let precipProb: Double
        if let rainMm = decoded.rain?.oneHour, rainMm > 0 {
            precipProb = 1.0
        } else {
            precipProb = 0.0
        }

        return WeatherSnapshot(
            temperature: decoded.main.temp,
            condition: decoded.weather.first?.main ?? "Desconhecido",
            humidity: decoded.main.humidity,
            description: decoded.weather.first?.description ?? "Sem dados",
            precipProbability: precipProb
        )
    }
}

/// Estrutura que representa a resposta da API do OpenWeather.
private struct OpenWeatherResponse: Codable {
    struct Main: Codable {
        let temp: Double
        let humidity: Double
    }

    struct Weather: Codable {
        let main: String
        let description: String
    }

    // rain may be absent; when present, it can contain "1h" or "3h"
    struct Rain: Codable {
        // map JSON key "1h" to property oneHour
        let oneHour: Double?

        private enum CodingKeys: String, CodingKey {
            case oneHour = "1h"
        }
    }

    let weather: [Weather]
    let main: Main
    let rain: Rain?
}

/// Tipos de erro possíveis ao buscar o clima.
public enum WeatherError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case apiKeyMissing

    public var errorDescription: String? {
        switch self {
        case .invalidURL: return "URL de clima inválida."
        case .invalidResponse: return "Resposta inválida do servidor de clima."
        case .decodingError: return "Erro ao decodificar dados de clima."
        case .apiKeyMissing: return "Chave da API OpenWeather não configurada."
        }
    }
}
