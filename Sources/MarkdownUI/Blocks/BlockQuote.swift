import Markdown
import SwiftUI

struct BlockQuoteView: View {

  @Environment(\.blockQuoteStyle) private var style
  private let blockQuote: BlockQuote

  init(blockQuote: BlockQuote) {
    self.blockQuote = blockQuote
  }

  private var content: some View {
    BlockContainerView(container: blockQuote)
  }

  var body: some View {
    let configuration = BlockQuoteStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultBlockQuoteStyle: BlockQuoteStyle {
  func makeBody(configuration: Configuration) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      configuration.content
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
  }
}

// MARK: - Style

@MainActor
public protocol BlockQuoteStyle: DynamicProperty {

  typealias Configuration = BlockQuoteStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func blockQuoteStyle(_ style: some BlockQuoteStyle) -> some View {
    environment(\.blockQuoteStyle, style)
  }
}

extension Scene {

  public func blockQuoteStyle(_ style: some BlockQuoteStyle) -> some Scene {
    environment(\.blockQuoteStyle, style)
  }
}

// MARK: Configuration

public struct BlockQuoteStyleConfiguration {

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
  @Entry fileprivate var blockQuoteStyle: any BlockQuoteStyle = DefaultBlockQuoteStyle()
}

// MARK: Resolution

extension BlockQuoteStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedBlockQuoteStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedBlockQuoteStyle<Style: BlockQuoteStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
