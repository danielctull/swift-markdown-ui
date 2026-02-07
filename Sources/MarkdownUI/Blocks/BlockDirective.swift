import Markdown
import SwiftUI

struct BlockDirectiveView: View {

  @Environment(\.blockDirectiveStyle) private var style
  private let blockDirective: BlockDirective

  init(blockDirective: BlockDirective) {
    self.blockDirective = blockDirective
  }

  private var content: some View {
    Text(blockDirective.format())
  }

  var body: some View {
    let configuration = BlockDirectiveStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultBlockDirectiveStyle: BlockDirectiveStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.content
  }
}

// MARK: - Style

@MainActor
public protocol BlockDirectiveStyle: DynamicProperty {

  typealias Configuration = BlockDirectiveStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func blockDirectiveStyle(_ style: some BlockDirectiveStyle) -> some View {
    environment(\.blockDirectiveStyle, style)
  }
}

extension Scene {

  public func blockDirectiveStyle(_ style: some BlockDirectiveStyle) -> some Scene {
    environment(\.blockDirectiveStyle, style)
  }
}

// MARK: Configuration

public struct BlockDirectiveStyleConfiguration {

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
  @Entry fileprivate var blockDirectiveStyle: any BlockDirectiveStyle = DefaultBlockDirectiveStyle()
}

// MARK: Resolution

extension BlockDirectiveStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedBlockDirectiveStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedBlockDirectiveStyle<Style: BlockDirectiveStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
