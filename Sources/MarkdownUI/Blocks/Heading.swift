import Markdown
import SwiftUI

struct HeadingView: View {

  @Environment(\.headingStyle) private var style
  private let heading: Heading

  init(heading: Heading) {
    self.heading = heading
  }

  var body: some View {
    let configuration = HeadingStyleConfiguration(
      level: heading.level,
      content: Text(AttributedString(markup: heading))
    )
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultHeadingStyle: HeadingStyle {
  func makeBody(configuration: Configuration) -> some View {

    let font: Font = switch configuration.level {
    case 1: .largeTitle
    case 2: .title
    case 3: .title2
    case 4: .title3
    case 5: .headline
    default: .subheadline
    }

    configuration.content
      .font(font)
  }
}

// MARK: - Style

@MainActor
public protocol HeadingStyle: DynamicProperty {

  typealias Configuration = HeadingStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func headingStyle(_ style: some HeadingStyle) -> some View {
    environment(\.headingStyle, style)
  }
}

extension Scene {

  public func headingStyle(_ style: some HeadingStyle) -> some Scene {
    environment(\.headingStyle, style)
  }
}

// MARK: Configuration

public struct HeadingStyleConfiguration {

  public struct Content: View {
    fileprivate let base: AnyView
    public var body: some View { base }
  }

  public struct Level: Equatable, Sendable {
    fileprivate let raw: Int
  }

  public let content: Content
  public let level: Level

  @MainActor
  fileprivate init(level: Int, content: some View) {
    self.level = Level(raw: level)
    self.content = Content(base: AnyView(content))
  }
}

extension HeadingStyleConfiguration.Level: ExpressibleByIntegerLiteral {
  public init(integerLiteral value: Int) {
    raw = value
  }
}

// MARK: Environment

extension EnvironmentValues {
  @Entry fileprivate var headingStyle: any HeadingStyle = DefaultHeadingStyle()
}

// MARK: Resolution

extension HeadingStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedHeadingStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedHeadingStyle<Style: HeadingStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}
