import SwiftUI

struct GarageView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.savedRockets.isEmpty {
                    Text("No rockets saved yet!")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    List(viewModel.savedRockets) { rocket in
                        HStack {
                            Text("🚀")
                                .font(.largeTitle)
                            VStack(alignment: .leading) {
                                Text(rocket.name)
                                    .font(.headline)
                                Text("Color: \(rocket.color)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Rocket Garage")
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}
