/// Copyright (c) 2026 Kodeco Inc.
///
/// Permission is hereby granted, free of charge, to any person obtaining a copy
/// of this software and associated documentation files (the "Software"), to deal
/// in the Software without restriction, including without limitation the rights
/// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
/// copies of the Software, and to permit persons to whom the Software is
/// furnished to do so, subject to the following conditions:
///
/// The above copyright notice and this permission notice shall be included in
/// all copies or substantial portions of the Software.
///
/// Notwithstanding the foregoing, you may not use, copy, modify, merge, publish,
/// distribute, sublicense, create a derivative work, and/or sell copies of the
/// Software in any work that is designed, intended, or marketed for pedagogical or
/// instructional purposes related to programming, coding, application development,
/// or information technology.  Permission for such use, copying, modification,
/// merger, publication, distribution, sublicensing, creation of derivative works,
/// or sale is expressly withheld.
///
/// This project and source code may use libraries or frameworks that are
/// released under various Open-Source licenses. Use of those libraries and
/// frameworks are governed by their own individual licenses.
///
/// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
/// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
/// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
/// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
/// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
/// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
/// THE SOFTWARE.

import SwiftUI

struct SettingsView: View {
  @Environment(AppState.self)
  private var appState

  var body: some View {
    @Bindable var appState = appState

    GeometryReader { proxy in
      let activeDivisions = proxy.reservedRegions(kind: .division)
      let divisionActive =
        !activeDivisions.isEmpty ? activeDivisions[0].isActive : false

      Form {
        Toggle(
          "Enable All Reserved Regions",
          isOn: $appState.isReservedRegionEnabled
        )
        Toggle(
          "Enable Inactive Reserved Regions",
          isOn: $appState.isInactiveReservedRegionEnabled
        )
        Toggle(
          "Simulate Underscreen Camera",
          isOn: $appState.isSimulatingUnderscreenCamera
        )
      }
      .padding(.trailing, rightOffset(for: activeDivisions, in: proxy))
      // swiftlint:disable line_length
      .narrowMargin(when: divisionActive, edge: .trailing, amount: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 20))
      .narrowMargin(when: appState.isSimulatingUnderscreenCamera, edge: .top, amount: EdgeInsets(top: 70, leading: 0, bottom: 0, trailing: 0))
      // swiftlint:enable line_length
    }
  }

  private func rightOffset(
    for regions: [ReservedRegion],
    in proxy: GeometryProxy
  ) -> CGFloat {
    // 1. Filter for vertical divisions located in the right half of the current view
    let rightDivisions = regions.filter { region in
      let isVertical = region.frame.height > region.frame.width
      let isOnRightHalf = region.frame.midX >= proxy.size.width / 2
      return isVertical && isOnRightHalf
    }

    // 2. Find the leftmost edge (minX) of any division on the right side
    guard let leftmostMinX = rightDivisions.map(\.frame.minX).min() else {
      return 0
    }

    // 3. Calculate the distance from the view's right edge to the start of the division
    return max(0, proxy.size.width - leftmostMinX)
  }
}

struct MarginModifier: ViewModifier {
  var isActive: Bool
  var edge: Edge.Set
  var amount: EdgeInsets

  func body(content: Content) -> some View {
    if isActive {
      content
        .contentMargins(edge, amount, for: .scrollContent)
    } else {
      content
        .modifier(EmptyModifier())
    }
  }
}

extension View {
  func narrowMargin(when isActive: Bool, edge: Edge.Set, amount: EdgeInsets) -> some View {
    modifier(MarginModifier(isActive: isActive, edge: edge, amount: amount))
  }
}

#Preview {
  SettingsView()
}
