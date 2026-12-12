import HotwireNative
import UIKit

extension HotwireTab {
    // Each tab shows a Rails page and keeps its own back stack
    static let main: [HotwireTab] = [
        tab("Tanks", path: "/aquariums", image: "tab_tanks"),
        tab("Species", path: "/species", image: "tab_species"),
        tab("Me", path: "/me", image: "tab_me"),
    ]

    private static func tab(_ title: String, path: String, image: String) -> HotwireTab {
        HotwireTab(
            id: title.lowercased(),
            title: title,
            image: UIImage(named: image),
            url: baseURL.appending(path: path)
        )
    }

    // The Rails server, from the BASE_URL build setting (see project.yml)
    private static let baseURL: URL = {
        guard let string = Bundle.main.object(forInfoDictionaryKey: "AquatanksBaseURL") as? String,
              let url = URL(string: string) else {
            fatalError("AquatanksBaseURL is missing from Info.plist")
        }
        return url
    }()
}
