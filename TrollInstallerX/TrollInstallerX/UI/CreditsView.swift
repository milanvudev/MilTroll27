import SwiftUI

struct Credit: Identifiable {
    let id = UUID()
    let name: String
    let link: URL
}

let credits: [Credit] = [
    Credit(name: "opa334", link: URL(string: "https://github.com/opa334")!),
    Credit(name: "Alfie CG", link: URL(string: "https://github.com/alfiecg24")!),
    Credit(name: "JJTech", link: URL(string: "https://github.com/JJTech0130")!),
    Credit(name: "MilanVu", link: URL(string: "https://github.com/milanvudev")!),
    Credit(name: "ProcursusTeam", link: URL(string: "https://github.com/ProcursusTeam")!),
    Credit(name: "tihmstar", link: URL(string: "https://github.com/tihmstar")!),
    Credit(name: "Theos", link: URL(string: "https://github.com/theos/theos")!)
]

struct CreditsView: View {
    var body: some View {
        VStack {
            Text("Credits")
                .font(.system(size: 23, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .padding()

            HStack(alignment: .top) {
                VStack {
                    VStack(spacing: 3) {
                        ForEach(Array(0..<(credits.count / 2)), id: \.self) { index in
                            CreditRow(credit: credits[index])
                        }
                    }
                }

                VStack {
                    VStack(spacing: 3) {
                        ForEach(Array((credits.count / 2)..<credits.count), id: \.self) { index in
                            CreditRow(credit: credits[index])
                        }
                    }
                }
            }
        }
    }
}

struct CreditRow: View {
    let credit: Credit

    var body: some View {
        HStack {
            Link(destination: credit.link) {
                Text(credit.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .foregroundColor(.white.opacity(0.15))
        )
    }
}