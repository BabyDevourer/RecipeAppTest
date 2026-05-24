import Foundation

enum PersistenceError: Error {
    case fileNotFound
    case decodingError(Error)
    case encodingError(Error)
    case storageError(Error)
}

final class PersistenceService {
    static let shared = PersistenceService()
    
    private let fileName = "kitchen_recipes.json"
    
    private var fileURL: URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsDirectory.appendingPathComponent(fileName)
    }
    
    private init() {}
    
    /// Saves an array of recipes to the local file system.
    func save(_ recipes: [Recipe]) throws {
        do {
            let data = try JSONEncoder().encode(recipes)
            #if os(iOS)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
            #else
            try data.write(to: fileURL, options: [.atomic])
            #endif
        } catch let error as EncodingError {
            throw PersistenceError.encodingError(error)
        } catch {
            throw PersistenceError.storageError(error)
        }
    }
    
    /// Loads recipes from the local file system.
    func load() throws -> [Recipe] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return [] // Return empty if file doesn't exist yet
        }
        
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode([Recipe].self, from: data)
        } catch let error as DecodingError {
            throw PersistenceError.decodingError(error)
        } catch {
            throw PersistenceError.storageError(error)
        }
    }
}
