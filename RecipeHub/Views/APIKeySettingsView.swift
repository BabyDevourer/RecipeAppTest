import SwiftUI

struct APIKeySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(RecipeManager.self) private var recipeManager
    
    @State private var spoonacularKey: String = ""
    @State private var edamamAppId: String = ""
    @State private var edamamAppKey: String = ""
    @State private var tavilyKey: String = ""
    @State private var serperKey: String = ""
    
    @State private var showingSaveAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("RecipeHub uses secure XOR-obfuscated default keys to protect credentials when pushed to public repositories like GitHub. You can configure your own credentials below. Leave any field blank to fallback to the default keys.")
                        .font(.karla(size: 14))
                        .foregroundColor(Theme.foreground.opacity(0.7))
                        .padding(.vertical, 4)
                } header: {
                    Text("API Credential Management")
                        .font(.karla(size: 11, weight: .bold))
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Spoonacular API Key")
                            .font(.karla(size: 13, weight: .bold))
                            .foregroundColor(Theme.foreground)
                        TextField("Using Obfuscated Default", text: $spoonacularKey)
                            .font(.karla(size: 15))
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Spoonacular")
                        .font(.karla(size: 11, weight: .bold))
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Edamam App ID")
                            .font(.karla(size: 13, weight: .bold))
                            .foregroundColor(Theme.foreground)
                        TextField("Using Obfuscated Default", text: $edamamAppId)
                            .font(.karla(size: 15))
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        
                        Text("Edamam App Key")
                            .font(.karla(size: 13, weight: .bold))
                            .foregroundColor(Theme.foreground)
                            .padding(.top, 8)
                        TextField("Using Obfuscated Default", text: $edamamAppKey)
                            .font(.karla(size: 15))
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Edamam")
                        .font(.karla(size: 11, weight: .bold))
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tavily API Key")
                            .font(.karla(size: 13, weight: .bold))
                            .foregroundColor(Theme.foreground)
                        TextField("Using Obfuscated Default", text: $tavilyKey)
                            .font(.karla(size: 15))
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Tavily Search")
                        .font(.karla(size: 11, weight: .bold))
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Serper.dev API Key")
                            .font(.karla(size: 13, weight: .bold))
                            .foregroundColor(Theme.foreground)
                        TextField("Using Obfuscated Default", text: $serperKey)
                            .font(.karla(size: 15))
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Serper Google Search")
                        .font(.karla(size: 11, weight: .bold))
                }
                
                Section {
                    Button(role: .destructive) {
                        resetToDefaults()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Clear Custom Keys & Revert to Defaults")
                                .font(.karla(size: 15, weight: .bold))
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("API Keys Hub")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveKeys()
                        showingSaveAlert = true
                    }
                    .font(.karla(size: 16, weight: .bold))
                    .foregroundColor(Theme.primary)
                }
            }
            .onAppear(perform: loadKeys)
            .alert("Keys Updated", isPresented: $showingSaveAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your API keys configuration has been saved. Cache cleared to refresh sources.")
            }
        }
    }
    
    private func loadKeys() {
        spoonacularKey = UserDefaults.standard.string(forKey: "user_spoonacular_key") ?? ""
        edamamAppId = UserDefaults.standard.string(forKey: "user_edamam_app_id") ?? ""
        edamamAppKey = UserDefaults.standard.string(forKey: "user_edamam_app_key") ?? ""
        tavilyKey = UserDefaults.standard.string(forKey: "user_tavily_key") ?? ""
        serperKey = UserDefaults.standard.string(forKey: "user_serper_key") ?? ""
    }
    
    private func saveKeys() {
        UserDefaults.standard.set(spoonacularKey.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "user_spoonacular_key")
        UserDefaults.standard.set(edamamAppId.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "user_edamam_app_id")
        UserDefaults.standard.set(edamamAppKey.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "user_edamam_app_key")
        UserDefaults.standard.set(tavilyKey.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "user_tavily_key")
        UserDefaults.standard.set(serperKey.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "user_serper_key")
        
        recipeManager.clearCache()
    }
    
    private func resetToDefaults() {
        UserDefaults.standard.removeObject(forKey: "user_spoonacular_key")
        UserDefaults.standard.removeObject(forKey: "user_edamam_app_id")
        UserDefaults.standard.removeObject(forKey: "user_edamam_app_key")
        UserDefaults.standard.removeObject(forKey: "user_tavily_key")
        UserDefaults.standard.removeObject(forKey: "user_serper_key")
        
        loadKeys()
        recipeManager.clearCache()
        dismiss()
    }
}
