import Markdown
import SwiftUI

struct BlockContainerView: View {

  let container: any BlockContainer

  var body: some View {
    ForEach(Array(container.blockChildren.enumerated()), id: \.offset) {
      BlockView(block: $0.element)
    }
  }
}
