import Foundation

// MARK: - Logger Utility
class Logger {
    enum Level {
        case debug
        case info
        case warning
        case error
    }
    
    static func log(_ message: String, level: Level = .info, file: String = #file, function: String = #function, line: Int = #line) {
        #if DEBUG
        if !AppConfiguration.enableLogging { return }
        
        let filename = URL(fileURLWithPath: file).deletingPathExtension().lastPathComponent
        let timestamp = ISO8601DateFormatter().string(from: Date())
        
        let levelString: String
        switch level {
        case .debug:
            levelString = "🔍 DEBUG"
        case .info:
            levelString = "ℹ️ INFO"
        case .warning:
            levelString = "⚠️ WARNING"
        case .error:
            levelString = "❌ ERROR"
        }
        
        let logMessage = "[\(timestamp)] [\(levelString)] [\(filename).\(function):\(line)] \(message)"
        print(logMessage)
        #endif
    }
}

// MARK: - Extension for easy logging
extension Logger {
    static func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .debug, file: file, function: function, line: line)
    }
    
    static func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .info, file: file, function: function, line: line)
    }
    
    static func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .warning, file: file, function: function, line: line)
    }
    
    static func error(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .error, file: file, function: function, line: line)
    }
}
