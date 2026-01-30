import Markdown
import SwiftUI

struct ParagraphView: View {

  @Environment(\.paragraphStyle) private var style
  private let paragraph: Paragraph

  init(paragraph: Paragraph) {
    self.paragraph = paragraph
  }

  var body: some View {
    let configuration = ParagraphStyleConfiguration(
      content: Text(AttributedString(markup: paragraph))
    )
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultParagraphStyle: ParagraphStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol ParagraphStyle: DynamicProperty {

  typealias Configuration = ParagraphStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func paragraphStyle(_ style: some ParagraphStyle) -> some View {
    environment(\.paragraphStyle, style)
  }
}

extension Scene {

  public func paragraphStyle(_ style: some ParagraphStyle) -> some Scene {
    environment(\.paragraphStyle, style)
  }
}

// MARK: Configuration

public struct ParagraphStyleConfiguration {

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
  @Entry fileprivate var paragraphStyle: any ParagraphStyle = DefaultParagraphStyle()
}

// MARK: Resolution

extension ParagraphStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedParagraphStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedParagraphStyle<Style: ParagraphStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
