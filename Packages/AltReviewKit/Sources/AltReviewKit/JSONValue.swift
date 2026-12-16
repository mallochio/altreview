import Foundation
import OpenAPIRuntime

/// A dynamic JSON value used for OpenReview content and invitation templates.
enum JSONValue: Hashable, Sendable {
    /// A string value.
    case string(String)
    /// A numeric value.
    case number(Double)
    /// A Boolean value.
    case bool(Bool)
    /// An array value.
    case array([JSONValue])
    /// An object value.
    case object([String: JSONValue])
    /// A null value.
    case null

    /// The string value when this value is a string.
    var stringValue: String? {
        if case let .string(value) = self {
            return value
        }
        return nil
    }

    /// The numeric value when this value is a number.
    var doubleValue: Double? {
        if case let .number(value) = self {
            return value
        }
        return nil
    }

    /// The integer value when this value is an integral number.
    var intValue: Int? {
        guard let value = doubleValue, value.rounded() == value else {
            return nil
        }
        return Int(value)
    }

    /// The Boolean value when this value is a Boolean.
    var boolValue: Bool? {
        if case let .bool(value) = self {
            return value
        }
        return nil
    }

    /// The array value when this value is an array.
    var arrayValue: [JSONValue]? {
        if case let .array(value) = self {
            return value
        }
        return nil
    }

    /// The object value when this value is an object.
    var objectValue: [String: JSONValue]? {
        if case let .object(value) = self {
            return value
        }
        return nil
    }

    /// The value rendered as a form string when scalar.
    var scalarString: String? {
        switch self {
        case let .string(value):
            return value
        case let .number(value):
            if value.rounded() == value {
                return String(Int(value))
            }
            return String(value)
        case let .bool(value):
            return value ? "true" : "false"
        case .array, .object, .null:
            return nil
        }
    }

    /// Converts a loosely typed Foundation or OpenAPI value.
    static func from(_ value: Any?) -> JSONValue {
        guard let value else {
            return .null
        }
        if let string = value as? String {
            return .string(string)
        }
        if let bool = value as? Bool {
            return .bool(bool)
        }
        if let int = value as? Int {
            return .number(Double(int))
        }
        if let double = value as? Double {
            return .number(double)
        }
        if let container = value as? OpenAPIObjectContainer {
            return .object(container.value.mapValues { JSONValue.from($0) })
        }
        if let container = value as? OpenAPIArrayContainer {
            return .array(container.value.map { JSONValue.from($0) })
        }
        if let array = value as? [Any?] {
            return .array(array.map { JSONValue.from($0) })
        }
        if let array = value as? [Any] {
            return .array(array.map { JSONValue.from($0) })
        }
        if let object = value as? [String: Any?] {
            return .object(object.mapValues { JSONValue.from($0) })
        }
        if let object = value as? [String: Any] {
            return .object(object.mapValues { JSONValue.from($0) })
        }
        return .null
    }
}

extension JSONValue: Codable {
    /// Decodes a dynamic JSON value.
    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else if let value = try? container.decode([String: JSONValue].self) {
            self = .object(value)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unsupported JSON value."
            )
        }
    }

    /// Encodes a dynamic JSON value.
    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case let .string(value):
            try container.encode(value)
        case let .number(value):
            try container.encode(value)
        case let .bool(value):
            try container.encode(value)
        case let .array(value):
            try container.encode(value)
        case let .object(value):
            try container.encode(value)
        case .null:
            try container.encodeNil()
        }
    }
}
