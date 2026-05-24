import Foundation

struct SampleData {
    static let discoverRecipes: [Recipe] = [
        Recipe(
            title: "Mediterranean Harvest Bowl",
            author: "Editor's Pick",
            category: .vegan,
            ingredients: [
                Ingredient(name: "Quinoa", quantity: "1", unit: "cup"),
                Ingredient(name: "Roasted Chickpeas", quantity: "1", unit: "can"),
                Ingredient(name: "Tahini", quantity: "2", unit: "tbsp")
            ],
            instructions: "1. Cook quinoa.\n2. Roast chickpeas at 400°F for 20 mins.\n3. Make tahini dressing.\n4. Assemble bowl.",
            prepTimeMinutes: 10,
            cookTimeMinutes: 20,
            calories: 450,
            imageURL: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuDiNlbwr_dNo9sqO4dVQPrfuaikTVUazXV1QV75l9UHcCKixSGcfOKvBYI5QXdkMklCp1JxiqWCYbxD93In56-EOr1bSedWHFCUPJ00mjmkJA7adhDGGUbkBr2f-5AtX9EKy67uRg83CO22Pc5Tt5C1kt6SFhubbGmIRBvHYGfv4r-tUKYF16lt3Ft0N3Isl02iwMn3cY0BA9W7gFtko3-JZ6Zkt3FVoZIdep3MJop2_9gD0gkBRSSWbdvNk_K0mTc-b9gtow3cbA"),
            isLocal: false,
            dateCreated: Date()
        ),
        Recipe(
            title: "Stone-Fired Margherita",
            category: .italian,
            ingredients: [
                Ingredient(name: "Pizza Dough", quantity: "1"),
                Ingredient(name: "Fresh Mozzarella", quantity: "8", unit: "oz"),
                Ingredient(name: "Basil", quantity: "1", unit: "bunch")
            ],
            instructions: "1. Roll dough.\n2. Add toppings.\n3. Bake at 500°F for 10 minutes.",
            prepTimeMinutes: 15,
            cookTimeMinutes: 10,
            calories: 800,
            imageURL: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuDiHAqZIq-FDOR1MqVSubNkjl0tzBKgZP7pzXmq9gdMz0Cnl9ZewEWv9pzSXxON6CEshhXY21w4Y-wtuViwns0RUM-gRc8O2lVMjJlJ3ey4pEhAkFPTYSX1XP6A94v0thrte426_tXfnjwg0BlCXkTfkHze2DR2fs562U6wmLvWyhKRBfhgirbSkF3Z2IBB9zqA19dUbfIC1sRczGvHVK9nRDefGrT1c088l8TftesYQ3naq4swQqMPWl7x5euMTpODqNGyvwCV4w"),
            isLocal: false,
            dateCreated: Date()
        ),
        Recipe(
            title: "Wild Berry Fusion",
            category: .breakfast,
            ingredients: [
                Ingredient(name: "Mixed Berries", quantity: "1", unit: "cup"),
                Ingredient(name: "Almond Milk", quantity: "1", unit: "cup")
            ],
            instructions: "1. Blend all ingredients until smooth.",
            prepTimeMinutes: 5,
            cookTimeMinutes: 0,
            calories: 180,
            imageURL: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuAic3KQ9hss1ZupGWXvH9QUs4yfmylsquV6Ft4SvnzKPHuP6vDfHwE_i9QHsmFU5TEJ-xsWMyBa7nYM41rWotVQyzJ_cNHnbAkOv9pBfBQs9t5pJQ1lBZxJiFZzl3S0pPN976c_NRjYRdutnZzl0m8eDnyWt3ZacX_HEuy_in2eqwkfpeUKDS03Cipl_-fGnbMAXjJY7jrJqp1h07RxPeHetJnJf4FJwr1LegCNj3GK-RAAAMlosRwwik8aAAhV7b5s3GbXNlrpcw"),
            isLocal: false,
            dateCreated: Date()
        )
    ]
    
    static let kitchenRecipes: [Recipe] = [
        Recipe(
            title: "Spiced Harissa Shakshuka",
            category: .breakfast,
            ingredients: [
                Ingredient(name: "Eggs", quantity: "4", unit: ""),
                Ingredient(name: "Harissa Paste", quantity: "2", unit: "tbsp"),
                Ingredient(name: "Crushed Tomatoes", quantity: "1", unit: "can")
            ],
            instructions: "1. Sauté onions and garlic.\n2. Add tomatoes and harissa.\n3. Simmer. Crack eggs into sauce.\n4. Cook until eggs are set.",
            prepTimeMinutes: 10,
            cookTimeMinutes: 15,
            calories: 320,
            imageURL: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuDya91rTnVAn7sQWKlmwe8yRfJx_VmYGh_wNhBTYplPwWhf8FUJ32deQ-JfjdhiUHsWT7UIntvTVK9s4-W2WTWP02XWRyTGVDT1DBblO06g50wKtksvw3gBBFp2pT4tcgqtO4SssKYHmtbIwp9BKvKdzFSud1Gl-oBt4JaRIiK3GrL7xeKzZ-JDtapnnA7cAT1wRMU38B9zWYO8b8FDxxLeK25406t0QjBQMEjSWSTBdr2iFr_qEiQc6kokceMCRiTrkY0wm2K4UA"),
            isLocal: true,
            dateCreated: Date()
        ),
        Recipe(
            title: "Salmon Poke Bowl",
            category: .lunch,
            ingredients: [
                Ingredient(name: "Atlantic Salmon", quantity: "8", unit: "oz"),
                Ingredient(name: "Avocado", quantity: "1", unit: ""),
                Ingredient(name: "Citrus Vinaigrette", quantity: "2", unit: "tbsp")
            ],
            instructions: "1. Cube salmon and avocado.\n2. Toss with vinaigrette.\n3. Serve over rice.",
            prepTimeMinutes: 15,
            cookTimeMinutes: 0,
            calories: 420,
            imageURL: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuCBUM3vuRMJUimyLtpa8hM_6EsOr0DnfEhOB2kyC1Xd9n4O2uHVhnkDEoSd7l2k7fSvdR_lpeKjCBEoud5h0JuCJvstrYJC8ALUEg5MSBmpvw9lqGPR2EHvwE11KJXnBFt1hE-oAr5ah736T_faIcFfUhOLViIWV9KRdan9QZDiadgGxQTvNoTUG0R9THTPv4obgfvVDI2SYPUmUAhXJvaxo39v6OAU0LCuLPj4Ej6vTHOUh2qOIYM-iGSl5zQNql-uryvdNNmSxA"),
            isLocal: true,
            dateCreated: Date()
        )
    ]
}
