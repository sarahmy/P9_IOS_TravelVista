//
//  DetailViewController.swift
//  TravelVista
//
//  Created by Amandine Cousin on 18/12/2023.
//
import UIKit
import MapKit
import SwiftUI

final class DetailViewController: UIViewController, MKMapViewDelegate {

    // MARK: - Outlets (Storyboard)
    @IBOutlet weak var countryNameLabel: UILabel!
    @IBOutlet weak var capitalNameLabel: UILabel!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var mapButton: UIButton!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var embedMapView: UIView!
    @IBOutlet weak var titleView: UIView!
    @IBOutlet weak var rateView: UIView!

    // MARK: - Data
    var country: Country?

    // MARK: - SwiftUI Hosting
    private var titleHostingController: UIHostingController<TitleViewSwiftUI>?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        setCustomDesign()

        if let country = self.country {
            setUpData(country: country)
            embedTitleSwiftUIView(country: country) // ✅ migration ici
        }
    }

    // MARK: - Setup data (UIKit restant)
    private func setUpData(country: Country) {
        self.title = country.name

        // On garde les éléments UIKit hors titleView
        self.imageView.image = UIImage(named: country.pictureName)
        self.descriptionTextView.text = country.description

        // ⚠️ On ne met PLUS à jour les labels/stars UIKit dans titleView
        // self.countryNameLabel.text = country.name
        // self.capitalNameLabel.text = country.capital
        // self.setRateStars(rate: country.rate)

        // Carte d’aperçu (UIKit)
        self.setMapLocation(
            lat: country.coordinates.latitude,
            long: country.coordinates.longitude
        )
    }

    // MARK: - Custom design (UIKit)
    private func setCustomDesign() {
        // Styles carte ronde (d’après ton code)
        self.mapView.layer.cornerRadius = self.mapView.frame.size.width / 2
        self.embedMapView.layer.cornerRadius = self.embedMapView.frame.size.width / 2
        self.mapButton.layer.cornerRadius = self.mapButton.frame.size.width / 2

        self.mapView.layer.borderColor = UIColor(named: "CustomSand")?.cgColor
        self.mapView.layer.borderWidth = 2

        self.descriptionTextView.isEditable = false
    }

    private func setMapLocation(lat: Double, long: Double) {
        let initialLocation = CLLocationCoordinate2D(latitude: lat, longitude: long)
        let span = MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
        let region = MKCoordinateRegion(center: initialLocation, span: span)
        self.mapView.setRegion(region, animated: true)
        self.mapView.delegate = self
    }

    // MARK: - ✅ SwiftUI embed into titleView
    private func embedTitleSwiftUIView(country: Country) {
        // 1) Cacher l’ancien UIKit à l’intérieur de titleView (sans toucher storyboard)
        countryNameLabel.isHidden = true
        capitalNameLabel.isHidden = true
        rateView.isHidden = true

        // 2) Nettoyer si on ré-embed (sécurité)
        if let existing = titleHostingController {
            existing.willMove(toParent: nil)
            existing.view.removeFromSuperview()
            existing.removeFromParent()
            titleHostingController = nil
        }

        // 3) Créer la SwiftUI view
        let swiftUIView = TitleViewSwiftUI(
            countryName: country.name,
            capitalName: country.capital,
            rate: country.rate
        )

        // 4) Créer le HostingController
        let hostingController = UIHostingController(rootView: swiftUIView)
        titleHostingController = hostingController

        // 5) Lier UIKit <-> SwiftUI
        addChild(hostingController)
        titleView.addSubview(hostingController.view)

        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        hostingController.view.backgroundColor = .clear

        // 6) Contraintes pour qu’il prenne EXACTEMENT la place de titleView
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: titleView.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: titleView.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: titleView.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: titleView.trailingAnchor)
        ])

        hostingController.didMove(toParent: self)
    }

    // MARK: - Navigation to map screen (UIKit inchangé)
    @IBAction func showMap(_ sender: Any) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let nextViewController = storyBoard.instantiateViewController(withIdentifier: "MapViewController") as! MapViewController

        nextViewController.setUpData(
            capitalName: self.country?.capital,
            lat: self.country?.coordinates.latitude ?? 28.394857,
            long: self.country?.coordinates.longitude ?? 84.124008
        )

        self.navigationController?.pushViewController(nextViewController, animated: true)
    }
}
