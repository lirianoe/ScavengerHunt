import UIKit
import CoreLocation

class Task {
    let title: String
    let description: String
    var image: UIImage?
    var imageLocation: CLLocation?

    var isComplete: Bool {
        return image != nil
    }

    init(title: String, description: String) {
        self.title = title
        self.description = description
    }

    func set(_ image: UIImage, with location: CLLocation) {
        self.image = image
        self.imageLocation = location
    }
}//
//  Task.swift
//  ScavengerHuntProject
//
//  Created by Esther on 4/8/26.
//

