import Markdown
import SwiftUI

struct ThematicBreakView: View {

  @Environment(\.thematicBreakStyle) private var style
  private let thematicBreak: ThematicBreak

  init(thematicBreak: ThematicBreak) {
    self.thematicBreak = thematicBreak
  }

  private var content: some View {
    Text(thematicBreak.format())
  }

  var body: some View {
    let configuration = ThematicBreakStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultThematicBreakStyle: ThematicBreakStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol ThematicBreakStyle: DynamicProperty {

  typealias Configuration = ThematicBreakStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func thematicBreakStyle(_ style: some ThematicBreakStyle) -> some View {
    environment(\.thematicBreakStyle, style)
  }
}

extension Scene {

  public func thematicBreakStyle(_ style: some ThematicBreakStyle) -> some Scene {
    environment(\.thematicBreakStyle, style)
  }
}

// MARK: Configuration

public struct ThematicBreakStyleConfiguration {

  public struct Content: View {
    fileprivate let base: AnyView
    public var body: some View { base }
  }

  public let content: Content

  @MainActor
  fileprivate init(content: some View) {
    self.content = Content(base: AnyView(content))
  }
}

// MARK: Environment

extension EnvironmentValues {
  @Entry fileprivate var thematicBreakStyle: any ThematicBreakStyle = DefaultThematicBreakStyle()
}

// MARK: Resolution

extension ThematicBreakStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedThematicBreakStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedThematicBreakStyle<Style: ThematicBreakStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
