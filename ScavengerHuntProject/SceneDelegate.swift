import UIKit
import PhotosUI
import MapKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate, PHPickerViewControllerDelegate {

    var window: UIWindow?
    var currentVC: UIViewController?
    var mapView: MKMapView?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)

        // MAIN SCREEN
        let vc = UIViewController()
        vc.view.backgroundColor = .white
        vc.title = "Scavenger Hunt"

        self.currentVC = vc

        // BUTTON
        let button = UIButton(type: .system)
        button.setTitle("Add Photo", for: .normal)
        button.frame = CGRect(x: 50, y: 100, width: 300, height: 50)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(openPicker), for: .touchUpInside)
        vc.view.addSubview(button)

        // MAP
        let map = MKMapView()
        map.frame = CGRect(x: 0, y: 200, width: vc.view.frame.width, height: 500)
        map.backgroundColor = .lightGray
        vc.view.addSubview(map)
        self.mapView = map

        // NAVIGATION
        let nav = UINavigationController(rootViewController: vc)

        window.rootViewController = nav
        self.window = window
        window.makeKeyAndVisible()
    }

    // OPEN PICKER
    @objc func openPicker() {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self

        currentVC?.present(picker, animated: true)
    }

    // HANDLE IMAGE → REAL LOCATION ONLY
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard let result = results.first,
              let assetId = result.assetIdentifier else {
            return
        }

        // Get PHAsset (this contains metadata like location)
        let asset = PHAsset.fetchAssets(withLocalIdentifiers: [assetId], options: nil).firstObject

        // ❗ REQUIRE REAL LOCATION (NO HARDCODE)
        guard let coordinate = asset?.location?.coordinate else {
            print("❌ No location metadata found — use a photo taken with your camera")
            return
        }

        print("📍 Real Location: \(coordinate)")

        guard let mapView = self.mapView else { return }

        DispatchQueue.main.async {

            let region = MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
            )

            mapView.setRegion(region, animated: true)

            mapView.removeAnnotations(mapView.annotations)

            let annotation = MKPointAnnotation()
            annotation.coordinate = coordinate
            annotation.title = "Photo Location"

            mapView.addAnnotation(annotation)
        }
    }

    // REQUIRED EMPTY FUNCTIONS
    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}
}
