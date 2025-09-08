//
//  UIViewController.swift
//  NewsEvent
//
//  Created by Anna Baidakova on 08/09/2025.
//

import UIKit

extension UIViewController {
    static var topMost: UIViewController? {
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        
        let window = scenes
            .first(where: { $0.activationState == .foregroundActive })?
            .windows
            .first(where: { $0.isKeyWindow })
        
        var topViewController = window?.rootViewController
        
        while let presentedViewController = topViewController?.presentedViewController {
            topViewController = presentedViewController
        }
        
        return topViewController
    }
}
