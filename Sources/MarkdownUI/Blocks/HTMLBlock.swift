import Markdown
import SwiftUI

struct HTMLBlockView: View {

  @Environment(\.htmlBlockStyle) private var style
  private let htmlBlock: HTMLBlock

  init(htmlBlock: HTMLBlock) {
    self.htmlBlock = htmlBlock
  }

  private var content: some View {
    Text(htmlBlock.format())
  }

  var body: some View {
    let configuration = HTMLBlockStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultHTMLBlockStyle: HTMLBlockStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol HTMLBlockStyle: DynamicProperty {

  typealias Configuration = HTMLBlockStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func htmlBlockStyle(_ style: some HTMLBlockStyle) -> some View {
    environment(\.htmlBlockStyle, style)
  }
}

extension Scene {

  public func htmlBlockStyle(_ style: some HTMLBlockStyle) -> some Scene {
    environment(\.htmlBlockStyle, style)
  }
}

// MARK: Configuration

public struct HTMLBlockStyleConfiguration {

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
  @Entry fileprivate var htmlBlockStyle: any HTMLBlockStyle = DefaultHTMLBlockStyle()
}

// MARK: Resolution

extension HTMLBlockStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedHTMLBlockStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedHTMLBlockStyle<Style: HTMLBlockStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
