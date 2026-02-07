import Markdown
import SwiftUI

public struct DocumentView: View {

  @Environment(\.documentStyle) private var style
  private let document: Document

  private var content: some View {
    BlockContainerView(container: document)
  }

  public init(document: Document) {
    self.document = document
  }

  public var body: some View {
    let configuration = DocumentStyleConfiguration(content: content)
    AnyView(style.resolve(configuration: configuration))
  }
}

private struct DefaultDocumentStyle: DocumentStyle {
  func makeBody(configuration: Configuration) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      configuration.content
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
  }
}

// MARK: - Style

@MainActor
public protocol DocumentStyle: DynamicProperty {

  typealias Configuration = DocumentStyleConfiguration
  associatedtype Body: View

  @ViewBuilder @MainActor
  func makeBody(configuration: Configuration) -> Body
}

extension View {

  public func documentStyle(_ style: some DocumentStyle) -> some View {
    environment(\.documentStyle, style)
  }
}

extension Scene {

  public func documentStyle(_ style: some DocumentStyle) -> some Scene {
    environment(\.documentStyle, style)
  }
}

// MARK: Configuration

public struct DocumentStyleConfiguration {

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
  @Entry fileprivate var documentStyle: any DocumentStyle = DefaultDocumentStyle()
}

// MARK: Resolution

extension DocumentStyle {

  fileprivate func resolve(configuration: Configuration) -> some View {
    ResolvedDocumentStyle(style: self, configuration: configuration)
  }
}

private struct ResolvedDocumentStyle<Style: DocumentStyle>: View {

  let style: Style
  let configuration: Style.Configuration

  var body: some View {
    style.makeBody(configuration: configuration)
  }
}






enum Style {

  struct Document: DocumentStyle {
    func makeBody(configuration: Configuration) -> some View {
      VStack(alignment: .leading, spacing: 16) {
        configuration.content
          .fontDesign(.serif)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      }
    }
  }

  struct Heading: HeadingStyle {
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
        .fontWeight(.bold)

    }
  }

  struct Paragraph: ParagraphStyle {
    func makeBody(configuration: Configuration) -> some View {
      configuration.content
        .fontWeight(.light)
    }
  }

  struct CodeBlock: CodeBlockStyle {
    func makeBody(configuration: Configuration) -> some View {
      configuration.content
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background {
          RoundedRectangle(cornerRadius: 8)
            .fill(.gray.opacity(0.1))
          RoundedRectangle(cornerRadius: 8)
            .stroke(.gray.opacity(0.3))
        }
    }
  }

  struct BlockQuote: BlockQuoteStyle {
    func makeBody(configuration: Configuration) -> some View {
      VStack(alignment: .leading, spacing: 8) {
        configuration.content 
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      .padding()
      .background {
        RoundedRectangle(cornerRadius: 8)
          .fill(.blue.opacity(0.1))
        RoundedRectangle(cornerRadius: 8)
          .stroke(.blue.opacity(0.3))
      }
    }
  }
}

#Preview {



  let doc = DocumentView(document: Document(parsing: """
    # Heading 1
    
    ## Heading 2
    
    ### Heading 3
    
    #### Heading 4
    
    ##### Heading 5

    This is a paragraph with a [link](https://example.com) and **bold**, *italic* and ~strikethrough~ text.
    
    > Hello.
    > 
    > This is a block quote.
    > > with another one inside
    > >
    > > ooops
    
    ```swift
    var body: some View {
      style.makeBody(configuration: configuration)
    }
    ```
    
    ---

    Another paragraph
    """))

  ZStack {
    Color(nsColor: .textBackgroundColor)
      .edgesIgnoringSafeArea(.all)
    ScrollView {
      doc
        .padding()
    }
  }
  .frame(height: 600)
  .documentStyle(Style.Document())
  .headingStyle(Style.Heading())
  .paragraphStyle(Style.Paragraph())
  .codeBlockStyle(Style.CodeBlock())
  .blockQuoteStyle(Style.BlockQuote())
}
