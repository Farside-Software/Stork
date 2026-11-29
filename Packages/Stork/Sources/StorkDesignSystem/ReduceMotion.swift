//
//  ReduceMotion.swift
//  StorkDesignSystem
//
//  One shared place that honours the Reduce Motion accessibility setting. With it on,
//  springs, slides, scales, count-ups and looping effects do not play: state changes are
//  instant, or a short cross-fade where something appears or disappears.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public enum StorkMotion {
    /// The cross-fade used in place of a spring or a move when Reduce Motion is on.
    public static let fade: Animation = .easeInOut(duration: 0.2)

    /// Whether the system's Reduce Motion setting is on. For code without a view
    /// environment (state changes inside `withAnimation`, physics); views read the environment.
    public static var isReduced: Bool {
        #if canImport(UIKit) && !os(watchOS)
        UIAccessibility.isReduceMotionEnabled
        #else
        false
        #endif
    }

    /// `withAnimation` that plays a short fade instead of `animation` under Reduce Motion.
    @discardableResult
    public static func withAnimation<R>(_ animation: Animation? = .default, _ body: () throws -> R) rethrows -> R {
        try SwiftUI.withAnimation(isReduced ? fade : animation, body)
    }

    /// The animation to use given the setting: unchanged when motion is allowed, otherwise
    /// `nil` (instant) or a plain fade when `fade` is true.
    public static func animation(_ animation: Animation?, reduceMotion: Bool, fade: Bool = false) -> Animation? {
        guard reduceMotion else { return animation }
        return fade && animation != nil ? Self.fade : nil
    }
}

private struct StorkAnimationModifier<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation?
    let fade: Bool
    let value: V

    func body(content: Content) -> some View {
        content.animation(StorkMotion.animation(animation, reduceMotion: reduceMotion, fade: fade), value: value)
    }
}

private struct StorkTransitionModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let transition: AnyTransition

    func body(content: Content) -> some View {
        content.transition(reduceMotion ? .opacity : transition)
    }
}

private struct StorkNumericTextModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Double

    func body(content: Content) -> some View {
        content.contentTransition(reduceMotion ? .identity : .numericText(value: value))
    }
}

public extension View {
    /// `animation(_:value:)` that plays nothing (or a fade) when Reduce Motion is on.
    func storkAnimation<V: Equatable>(_ animation: Animation?, fade: Bool = false, value: V) -> some View {
        modifier(StorkAnimationModifier(animation: animation, fade: fade, value: value))
    }

    /// `transition(_:)` that becomes a plain fade when Reduce Motion is on.
    func storkTransition(_ transition: AnyTransition) -> some View {
        modifier(StorkTransitionModifier(transition: transition))
    }

    /// The rolling-digits transition for changing numbers; digits swap instantly under Reduce Motion.
    func storkNumericText(value: Double) -> some View {
        modifier(StorkNumericTextModifier(value: value))
    }
}
