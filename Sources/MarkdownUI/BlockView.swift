import Markdown
import SwiftUI

struct BlockView: View {

  let block: any BlockMarkup

  var body: some View {
    switch block {
    case let blockQuote as BlockQuote: BlockQuoteView(blockQuote: blockQuote)
    case let codeBlock as CodeBlock: CodeBlockView(codeBlock: codeBlock)
    case let document as Document: DocumentView(document: document)
    case let heading as Heading: HeadingView(heading: heading)
    case let htmlBlock as HTMLBlock: HTMLBlockView(htmlBlock: htmlBlock)
    case let listItem as ListItem: ListItemView(listItem: listItem)
    case let orderedList as OrderedList: OrderedListView(orderedList: orderedList)
    case let paragraph as Paragraph: ParagraphView(paragraph: paragraph)
    case let table as Markdown.Table: TableView(table: table)
    case let thematicBreak as ThematicBreak: ThematicBreakView(thematicBreak: thematicBreak)
    case let unorderedList as UnorderedList: UnorderedListView(unorderedList: unorderedList)
    case let container as BlockContainer: BlockContainerView(container: container)
    default: EmptyView()
    }
  }
}
