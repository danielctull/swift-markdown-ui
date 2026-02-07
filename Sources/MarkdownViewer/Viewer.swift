import Markdown
import MarkdownUI
import SwiftUI

struct Viewer: View {

  let document: Document

  var body: some View {
    ZStack {
      Color.white
        .edgesIgnoringSafeArea(.all)
      ScrollView {
        DocumentView(document: document)
          .codeBlockStyle(CodeBlock())
          .padding()
      }
    }
  }
}

private struct CodeBlock: CodeBlockStyle {

  func makeBody(configuration: Configuration) -> some View {
    configuration.content
      .padding()
      .background(RoundedRectangle(cornerRadius: 4))
//      .border(RoundedRectangle(cornerRadius: 4), width: 1)
  }
}
