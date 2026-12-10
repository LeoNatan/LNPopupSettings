//
//  SettingsViewController.swift
//  LNPopupSettings
//
//  Created by Léo Natan on 2023-12-15.
//  Copyright © 2023-2024 Léo Natan. All rights reserved.
//

import SwiftUI

extension Notification.Name {
	static let textVisited = Notification.Name("textVisited")
}

extension UserDefaults {
	func object(forKey setting: PopupSetting) -> Any? {
		object(forKey: setting.rawValue)
	}
	
	func integer(forKey setting: PopupSetting) -> Int {
		integer(forKey: setting.rawValue)
	}
	
	func bool(forKey setting: PopupSetting) -> Bool {
		bool(forKey: setting.rawValue)
	}
	
	func set(_ value: Any?, forKey setting: PopupSetting) {
		set(value, forKey: setting.rawValue)
	}
	
	func removeObject(forKey setting: PopupSetting) {
		removeObject(forKey: setting.rawValue)
	}
}

extension AppStorage {
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value == Bool {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value == Int {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value == Double {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value == String {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value == URL {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value == Data {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value : RawRepresentable, Value.RawValue == Int {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
	public init(wrappedValue: Value, _ key: PopupSetting, store: UserDefaults? = nil) where Value : RawRepresentable, Value.RawValue == String {
		self.init(wrappedValue: wrappedValue, key.rawValue, store: store)
	}
}

@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, *)
extension AppStorage where Value : ExpressibleByNilLiteral {
	public init(_ key: PopupSetting, store: UserDefaults? = nil) where Value == Bool? {
		self.init(key.rawValue, store: store)
	}
	public init(_ key: PopupSetting, store: UserDefaults? = nil) where Value == Int? {
		self.init(key.rawValue, store: store)
	}
	public init(_ key: PopupSetting, store: UserDefaults? = nil) where Value == Double? {
		self.init(key.rawValue, store: store)
	}
	public init(_ key: PopupSetting, store: UserDefaults? = nil) where Value == String? {
		self.init(key.rawValue, store: store)
	}
	public init(_ key: PopupSetting, store: UserDefaults? = nil) where Value == URL? {
		self.init(key.rawValue, store: store)
	}
	public init(_ key: PopupSetting, store: UserDefaults? = nil) where Value == Data? {
		self.init(key.rawValue, store: store)
	}
}

extension UIBlurEffect.Style {
	static let glass = UIBlurEffect.Style(rawValue: -1)!
	static let clearGlass = UIBlurEffect.Style(rawValue: -2)!
	static let shinyGlass = UIBlurEffect.Style(rawValue: -3)!
	static let `default` = UIBlurEffect.Style(rawValue: 0xffff)!
}

#if LNPOPUP

import LNPopupController

fileprivate extension Picker where Label == EmptyView {
	init(selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
		self.init(selection: selection, content: content) {
			EmptyView()
		}
	}
}

@MainActor fileprivate var isLNPopupUIExample: Bool = {
	return ProcessInfo.processInfo.processName == "LNPopupUIExample"
}()

fileprivate extension String {
	func matches(_ another: String) -> Bool {
		return range(of: another, options: [.caseInsensitive]) != nil
	}
}

@MainActor
fileprivate struct LNText: View {
	let text: Text
	public init(_ content: String) {
		NotificationCenter.default.post(name: .textVisited, object: content)
		
		@AppStorage(PopupSetting.forceRTL) var forceRTL: Bool = false
		@AppStorage("NSForceRightToLeftLocalizedStrings") var systemForceRTL: Bool = false
		
		if forceRTL == false && systemForceRTL == false {
			text = Text(LocalizedStringKey(content))
		} else {
			text = Text(Bundle.main.localizedString(forKey: content, value: nil, table: nil))
		}
	}
	
	var body: some View {
		text
	}
}

@MainActor
fileprivate func LNTextCollector<Content>(_ container: inout [String], content: () -> Content) -> Content {
	var results = [String]()
	
	let observer = NotificationCenter.default.addMainQueueObserver(forName: .textVisited, object: nil) { note in
		results.append(note.object as! String)
	}
	
	let rv = content()
	
	NotificationCenter.default.removeObserver(observer)
	container.append(contentsOf: results)
	
	return rv
}

@MainActor
fileprivate struct LNSettingsIcon: View {
	let systemImage: String
	let color: Color
	
	var body: some View {
		let size = 29.0
		RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
			.fill(color.gradient)
			.frame(width: size, height: size)
			.overlay {
				Image(systemName: systemImage)
					.font(.system(size: 12.5, weight: .medium))
					.foregroundStyle(.white)
			}
			.colorScheme(.light)
	}
}

@MainActor
fileprivate struct LNMenuPicker<SelectionValue: Hashable, Content: View>: View {
	let title: String
	let titleText: LNText
	let selection: Binding<SelectionValue>
	let content: Content
	
	init(_ title: String, selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
		self.title = title
		self.titleText = LNText(title)
		self.selection = selection
		self.content = content()
	}
	
	var body: some View {
		HStack {
			titleText
			Spacer()
			Picker(selection: selection) {
				content
			} label: {
				Text(LocalizedStringKey(title))
			}
			.pickerStyle(.menu)
			.labelsHidden()
			.fixedSize()
		}
	}
}

fileprivate struct LNToggle: View {
	let isHidden: Bool
	let title: LNText
	let isOn: Binding<Bool>
	let onTapGesture: (() -> Void)?
	
	init(_ title: String, isOn: Binding<Bool>, searchString: String, onTapGesture: (() -> Void)? = nil) {
		isHidden = searchString.isEmpty == false && title.matches(searchString) == false
		self.title = LNText(title)
		self.isOn = isOn
		self.onTapGesture = onTapGesture
	}
	
	var body: some View {
		if isHidden {
			EmptyView()
		} else {
			HStack {
#if targetEnvironment(macCatalyst)
				title.fixedSize()
				Spacer()
#endif
				ZStack(alignment: .trailing) {
					Toggle(isOn: isOn, label: {
						title
					})
					.allowsHitTesting(onTapGesture == nil)
#if targetEnvironment(macCatalyst)
					.labelsHidden()
#endif
					if let onTapGesture {
						Color.red.opacity(0.001).onTapGesture(perform: onTapGesture)
					}
				}
#if targetEnvironment(macCatalyst)
				.offset(x: 15)
#endif
			}
		}
	}
}

@MainActor
fileprivate struct SearchAdaptingSection<Content, Header, Footer> {
	let searchString: String
	let searchTerms: [String]
	let isPicker: Bool
	
	let content: Content
	let header: Header
	let footer: Footer
	
	@Environment(\.isSearching) private var isSearching
}

fileprivate protocol PickerProtocol {}
extension Picker : PickerProtocol {}

extension SearchAdaptingSection: View where Content: View, Header: View, Footer: View {
	init(_ searchString: String, includeHeaderAndFooter include: Bool = false, @ViewBuilder content: (String) -> Content, @ViewBuilder header: () -> Header, @ViewBuilder footer: () -> Footer) {
		self.searchString = searchString
		var searchTerms = [String]()
		
		self.header = LNTextCollector(&searchTerms) {
			header()
		}
		self.footer = LNTextCollector(&searchTerms) {
			footer()
		}
		
		let matchesHeaderOrFooter = include && !searchString.isEmpty && searchTerms.firstIndex(where: { $0.matches(searchString) }) != nil
		
		self.content = LNTextCollector(&searchTerms) {
			content(matchesHeaderOrFooter ? "" : searchString)
		}
		isPicker = self.content is PickerProtocol
		
		self.searchTerms = searchTerms
	}
	
	@ViewBuilder var body: some View {
		if searchString.isEmpty == false && (searchTerms.isEmpty || searchTerms.first(where: { $0.matches(searchString) }) == nil) {
			EmptyView()
		} else {
			if content is EmptyView == false && !isPicker && isSearching {
				content
			} else {
				Section {
					content
						.settingsRowBackground()
				} header: {
//					if searchString.isEmpty {
						header
//					}
				} footer: {
					if searchString.isEmpty || content is EmptyView {
						footer
					}
				}
			}
		}
	}
}

extension SearchAdaptingSection where Content: View, Header: View, Footer == EmptyView {
	init(_ searchString: String, includeHeaderAndFooter include: Bool = false, @ViewBuilder content: (String) -> Content, @ViewBuilder header: () -> Header) {
		self.searchString = searchString
		var searchTerms = [String]()
		
		self.header = LNTextCollector(&searchTerms) {
			header()
		}
		self.footer = EmptyView()
		
		let matchesHeaderOrFooter = include && !searchString.isEmpty && searchTerms.firstIndex(where: { $0.matches(searchString) }) != nil
		
		self.content = LNTextCollector(&searchTerms) {
			content(matchesHeaderOrFooter ? "" : searchString)
		}
		isPicker = self.content is PickerProtocol
		
		self.searchTerms = searchTerms
	}
}

extension SearchAdaptingSection where Content: View, Header == EmptyView, Footer: View {
	init(_ searchString: String, includeHeaderAndFooter include: Bool = false, @ViewBuilder content: (String) -> Content, @ViewBuilder footer: () -> Footer) {
		self.searchString = searchString
		var searchTerms = [String]()
		
		self.header = EmptyView()
		self.footer = LNTextCollector(&searchTerms) {
			footer()
		}
		
		let matchesHeaderOrFooter = include && !searchString.isEmpty && searchTerms.firstIndex(where: { $0.matches(searchString) }) != nil
		
		self.content = LNTextCollector(&searchTerms) {
			content(matchesHeaderOrFooter ? "" : searchString)
		}
		isPicker = self.content is PickerProtocol
		
		self.searchTerms = searchTerms
	}
}

fileprivate struct PickerGroupContent {
	@ViewBuilder let content: () -> any View
	@ViewBuilder let footer: () -> any View
}

fileprivate struct PickerGroupContentFulfilled {
	var content: any View
	var footer: any View
}

@resultBuilder
fileprivate struct ArrayBuilder<T> {
	public static func build<U>(@ArrayBuilder<U> children: () -> [U]) -> [U] {
		children()
	}
	
	public static func buildPartialBlock(first: T) -> [T] { [first] }
	public static func buildPartialBlock(first: T?) -> [T] { if let first { [first] } else { [] } }
	public static func buildPartialBlock(first: [T]) -> [T] { first }
	public static func buildPartialBlock(accumulated: [T], next: T) -> [T] { accumulated + [next] }
	public static func buildPartialBlock(accumulated: [T], next: T?) -> [T] { accumulated + (next != nil ? [next!] : []) }
	public static func buildPartialBlock(accumulated: [T], next: [T]) -> [T] { accumulated + next }
	
	// Empty block
	public static func buildBlock() -> [T] { [] }
	
	// Empty partial block. Useful for switch cases to represent no elements.
	public static func buildPartialBlock(first: Void) -> [T] { [] }
	
	// Impossible partial block. Useful for fatalError().
	public static func buildPartialBlock(first: Never) -> [T] {}
	
	// Block for an 'if' condition.
	public static func buildIf(_ element: [T]?) -> [T] { element ?? [] }
	
	// Block for an 'if' condition which also have an 'else' branch.
	public static func buildEither(first: [T]) -> [T] { first }
	
	// Block for the 'else' branch of an 'if' condition.
	public static func buildEither(second: [T]) -> [T] { second }
	
	// Block for an array of elements. Useful for 'for' loops.
	public static func buildArray(_ components: [[T]]) -> [T] { components.flatMap { $0 } }
}

fileprivate typealias PickerGroupContentBuilder = ArrayBuilder<PickerGroupContent>

@MainActor
fileprivate extension View {
	@ViewBuilder
	func settingsRowBackground() -> some View {
#if targetEnvironment(macCatalyst)
		listRowBackground(Color(.secondarySystemFill))
#else
		self
#endif
	}
}

fileprivate struct SearchAdaptingPickerGroup<Header: View, SelectionValue: Hashable>: View {
	let searchString: String
	let searchTerms: [String]
	let selection: Binding<SelectionValue>
	
	let content: [PickerGroupContentFulfilled]
	let header: Header
	
	init(_ searchString: String, selection: Binding<SelectionValue>, @PickerGroupContentBuilder content: () -> [PickerGroupContent], @ViewBuilder header: () -> Header) {
		self.searchString = searchString
		self.selection = selection
		
		var searchTerms = [String]()
		
		self.content = LNTextCollector(&searchTerms) {
			content().map { PickerGroupContentFulfilled(content: $0.content(), footer: $0.footer()) }
		}
		
		self.header = LNTextCollector(&searchTerms) {
			header()
		}
		
		self.searchTerms = searchTerms
	}
	
	var body: some View {
		if !searchString.isEmpty && searchTerms.first(where: { $0.matches(searchString) }) == nil {
			EmptyView()
		} else {
			if !searchString.isEmpty {
				SearchAdaptingSection("") { _ in
					Picker(selection: selection) {
						ForEach(Array(content.enumerated()), id: \.offset) {
							AnyView(erasing: $1.content)
								.settingsRowBackground()
						}
					}
				} header: {
					header
				}
			}
			else {
				ForEach(content.indices, id: \.self) { idx in
					let current = content[idx]
					SearchAdaptingSection("") { _ in
						Picker(selection: selection) {
							AnyView(erasing: current.content)
								.settingsRowBackground()
						}
					} header: {
						if idx == 0 {
							header
						} else {
							EmptyView()
						}
					} footer: {
						AnyView(current.footer)
					}
				}
			}
		}
	}
}

@MainActor
struct PopupSettings: DynamicProperty {
	@AppStorage(.barStyle, store: .settings) var barStyle: LNPopupBar.Style = .default
	@AppStorage(.interactionStyle, store: .settings) var interactionStyle: UIViewController.__PopupInteractionStyle = .automatic
	@AppStorage(.closeButtonStyle, store: .settings) var closeButtonStyle: LNPopupCloseButton.Style = .default
	@AppStorage(.closeButtonPositioning, store: .settings) var closeButtonPositioning: LNPopupCloseButton.Positioning = .default
	@AppStorage(.progressViewStyle, store: .settings) var progressViewStyle: LNPopupBar.ProgressViewStyle = .default
	@AppStorage(.marqueeEnabled, store: .settings) var marqueeEnabled: Bool = false
	@AppStorage(.marqueeCoordinationEnabled, store: .settings) var marqueeCoordinationEnabled: Bool = true
	@AppStorage(.hapticFeedbackEnabled, store: .settings) var hapticFeedback: Bool = true
	@AppStorage(.enableIndirectPointerInteraction, store: .settings) var enableIndirectPointerInteraction: Bool = false
	@AppStorage(.enableOpenOverSplitView, store: .settings) var enableOpenOverSplitView: Bool = LNPopupSettingsIsCatalyst() || UIDevice.current.userInterfaceIdiom == .pad
	@AppStorage(.enableAvoidPrimaryColumn, store: .settings) var enableAvoidPrimaryColumn: Bool = LNPopupSettingsIsCatalyst() || UIDevice.current.userInterfaceIdiom == .pad
	@AppStorage(.visualEffectViewBlurEffect, store: .settings) var blurEffectStyle: UIBlurEffect.Style = .default
	@AppStorage(.shineEnabled, store: .settings) var shineEnabled: Bool = false
	
	@AppStorage(.transitionType, store: .settings) var transitionType: Int = 0
	@AppStorage(.extendBar, store: .settings) var extendBar: Bool = true
	@AppStorage(.minimizationEnabled, store: .settings) var minimizationEnabled: Bool = true
	@AppStorage(.adjustsTabBarLayout, store: .settings) var adjustsTabBarLayout: Bool = true
	@AppStorage(.limitFloatingWidth, store: .settings) var limitFloatingWidth: Bool = true
	@AppStorage(.hidesBottomBarWhenPushed, store: .settings) var hideBottomBar: Bool = true
	@AppStorage(.disableScrollEdgeAppearance, store: .settings) var disableScrollEdgeAppearance: Bool = false
	@AppStorage(.customBarEverywhereEnabled, store: .settings) var customPopupBar: Bool = false
	@AppStorage(.enableCustomizations, store: .settings) var enableCustomizations: Bool = false
	@AppStorage(.contextMenuEnabled, store: .settings) var contextMenu: Bool = false
	@AppStorage(.touchVisualizerEnabled, store: .settings) var touchVisualizer: Bool = false
	
	@AppStorage(.barHideContentView, store: .settings) var hidePopupBarContentView: Bool = false
	@AppStorage(.barHideShadow, store: .settings) var hidePopupBarShadow: Bool = false
	@AppStorage(.barEnableLayoutDebug, store: .settings) var layoutDebug: Bool = false
	@AppStorage(.barEnableTitleLayoutDebug, store: .settings) var titleLayoutDebug: Bool = false
	@AppStorage(.barEnableButtonLayoutDebug, store: .settings) var buttonLayoutDebug: Bool = false
	@AppStorage(.enableSlowTransitionsDebug, store: .settings) var enableSlowTransitionsDebug: Bool = false
	@AppStorage(.forceRTL) var forceRTL: Bool = false
	@AppStorage(.debugScaling, store: .settings) var debugScaling: Double = 0
	
	@AppStorage(.tabBarHasSidebar, store: .settings) var tabBarHasSidebar: Bool = true
	@AppStorage(.invertDemoSceneColors, store: .settings) var invertDemoSceneColors: Bool = true
	@AppStorage(.longerLoremIpsumTitles, store: .settings) var longerLoremIpsumTitles: Bool = false
	@AppStorage(.disableDemoSceneColors, store: .settings) var disableDemoSceneColors: Bool = false
	@AppStorage(.enableFunkyInheritedFont, store: .settings) var enableFunkyInheritedFont: Bool = false
	@AppStorage(.disableSearchTab, store: .settings) var disableSearchTab: Bool = false
	@AppStorage(.enableProminentSearchTab, store: .settings) var enableProminentSearchTab: Bool = true
	
	@AppStorage(.enableCustomLabels, store: .settings) var enableCustomLabels: Bool = false
	@AppStorage(.useScrollingPopupContent, store: .settings) var useScrollingPopupContent: Int = 0
	
	@AppStorage(.duoVerticalBarBehavior, store: .settings) var duoVerticalBarBehavior: Int = 0
	@AppStorage(.duoPopupContentVerticalBarBehavior, store: .settings) var duoPopupContentVerticalBarBehavior: Int = 0
	@AppStorage(.duoBarButtonItemAxisBehavior, store: .settings) var duoBarButtonItemAxisBehavior: Int = 0
	@AppStorage(.duoEmbedContentInArrangementView, store: .settings) var duoEmbedContentInArrangementView: Bool = false
}

let livePreviewHeight: CGFloat = 240

enum SettingsPage: Hashable, CaseIterable, Identifiable {
	case popupBars
	case demoScenes
	case debug
	case presentation
	case duo

	var title: LocalizedStringKey {
		switch self {
		case .popupBars:
			"Popup Bars & Content"
		case .demoScenes:
			"Demo Scenes"
		case .debug:
			"Debug"
		case .presentation:
			"Presentation & Demonstration"
		case .duo:
			"iPhone Duo"
		}
	}

	var id: Self {
		self
	}

	var parent: SettingsPage? {
		switch self {
		case .duo:
			.demoScenes
		default:
			nil
		}
	}

	var systemImage: String? {
		switch self {
		case .popupBars:
			"rectangle.bottomthird.inset.filled"
		case .demoScenes:
			"iphone.app.switcher"
		case .debug:
			"hammer.fill"
		case .presentation:
			"hand.tap.fill"
		case .duo:
			nil
		}
	}

	var color: Color {
		switch self {
		case .popupBars:
			.pink
		case .demoScenes:
			.green
		case .debug:
			.gray
		case .presentation:
			.blue
		case .duo:
			.yellow
		}
	}
}

struct SettingsForm : View {
	let settings = PopupSettings()
	
	@Environment(\.presentationMode) var presentationMode
	@Environment(\.isSearching) private var isSearching
	@Environment(\.dismissSearch) private var dismissSearch
	@Environment(\.verticalSizeClass) private var verticalSizeClass
	
	@Binding var searchText: String
	
	let onDismiss: (() -> ())?
	let page: SettingsPage?
	
	init(searchText: Binding<String>, onDismiss: (() -> ())?, page: SettingsPage? = nil) {
		_searchText = searchText
		self.onDismiss = onDismiss
		self.page = page
	}
	
	struct TransitionType: Identifiable {
		let id: Int
		let title: String
		let description: String
		let popupUISupport: Bool
		
		var footerDescription: String {
			"**\(title)** \(description)."
		}
	}
	
	let transitionTypes: [TransitionType] = [
		TransitionType(id: 0, title: "Preferred", description: "uses \(isLNPopupUIExample ? "the `popupTransitionTarget()` modifier" : "`LNPopupImageView` as the image view")", popupUISupport: true),
		TransitionType(id: 2, title: "Full Content View", description: "uses a view that spans the entirety of the popup content view", popupUISupport: true),
		TransitionType(id: 1, title: "Generic", description: "uses a custom `UIView` for transition", popupUISupport: false),
	].filter { isLNPopupUIExample == false || $0.popupUISupport == true }
	
	func transitionTypeFooterDescription() -> String {
		transitionTypes.map { $0.footerDescription }.joined(separator: "\n")
	}
	
	var versionString: String {
		"\(Bundle.main.infoDictionary!["CFBundleDisplayName"] as! String) Version \(Bundle.main.infoDictionary!["CFBundleShortVersionString"] as! String)"
	}
	
	func pageLabel(_ page: SettingsPage) -> some View {
		Label {
			Text(page.title)
		} icon: {
			if let systemImage = page.systemImage {
				LNSettingsIcon(systemImage: systemImage, color: page.color)
			}
		}
	}
	
	@ViewBuilder
	func pageSettings(_ page: SettingsPage) -> some View {
		switch page {
		case .popupBars:
			popupSettings()
		case .demoScenes:
			demoSceneSettings()
		case .debug:
			debugSettings()
		case .presentation:
			presentationSettings()
		case .duo:
			if #available(iOS 27.1, *) {
				iPhoneDuoSettings()
			}
		}
	}
	
	func pageMatchesSearch(_ page: SettingsPage) -> Bool {
		guard searchText.isEmpty == false else {
			return true
		}
		
		var searchTerms = [String]()
		_ = LNTextCollector(&searchTerms) {
			pageSettings(page)
		}
		return searchTerms.contains { $0.matches(searchText) }
	}
	
	@available(iOS 17.0, *) @ViewBuilder
	func livePreview() -> some View {
		SettingsLivePreview()
			.frame(height: livePreviewHeight)
			.listRowInsets(EdgeInsets())
	}
	
	@ViewBuilder
	func pageContent(_ page: SettingsPage) -> some View {
		let wantsPreview = page == .popupBars && isSearching == false
		let wantsPinnedPreview = verticalSizeClass == .regular
		
#if targetEnvironment(macCatalyst)
		popupSettingsForm {
			pageSettings(page)
		}
		.navigationTitle(page.title)
		.navigationBarTitleDisplayMode(.inline)
#else
		LivePreviewTopBar(wantsPreview: wantsPreview, wantsPinnedPreview: wantsPinnedPreview) {
			popupSettingsForm {
				pageSettings(page)
			}
		} previewContent: {
			if #available(iOS 17.0, *) {
				livePreview()
			}
		}
		.navigationTitle(page.title)
		.navigationBarTitleDisplayMode(.inline)
#endif
	}
	
	@ViewBuilder
	func deepSection(_ page: SettingsPage) -> some View {
#if targetEnvironment(macCatalyst)
		pageSettings(page)
#else
		if isSearching {
			pageSettings(page)
		} else {
			NavigationLink(value: page) {
				pageLabel(page)
			}
		}
#endif
	}
	
	@ToolbarContentBuilder
	func settingsToolbar() -> some ToolbarContent {
		ToolbarItem(id: "reset", placement: .topBarLeading) {
			Button {
				SettingsViewController.reset()
			} label: {
				Label(NSLocalizedString("Reset", comment: ""), systemImage: "arrow.counterclockwise")
					.labelStyle(.toolbar)
			}
#if targetEnvironment(macCatalyst)
			.buttonStyle(.plain)
#endif
		}
		ToolbarItem(id: "done", placement: .confirmationAction) {
			Button {
				if let onDismiss {
					onDismiss()
				} else {
					self.presentationMode.wrappedValue.dismiss()
				}
			} label: {
				Label(NSLocalizedString("Done", comment: ""), systemImage: "checkmark")
					.labelStyle(.toolbarDone)
			}
#if targetEnvironment(macCatalyst)
			.buttonStyle(.plain)
#endif
		}
	}
	
	@ViewBuilder
	func popupSettingsForm<C: View>(@ViewBuilder _ content: () -> C) -> some View {
		Form {
			content()
		}
		.scrollDismissesKeyboard(.immediately)
#if targetEnvironment(macCatalyst)
		.toggleStyle(.switch)
		.controlSize(.mini)
		.scrollContentBackground(.hidden)
#else
		.background {
			Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all)
		}
#endif
		.pickerStyle(.inline)
		.toolbar {
			settingsToolbar()
		}
#if targetEnvironment(macCatalyst)
		.contentMargins(.bottom, 12.0, for: .scrollIndicators)
#endif
		.animation(.default, value: settings.marqueeEnabled)
	}
	
	var body: some View {
		if let page {
			pageContent(page)
		} else {
			rootContent
		}
	}
	
	var rootContent: some View {
		var searchTerms = [String]()
		let form = LNTextCollector(&searchTerms) {
			popupSettingsForm {
				deepSection(.popupBars)
				deepSection(.demoScenes)
				deepSection(.debug)
				deepSection(.presentation)
				
				SearchAdaptingSection(searchText) { _ in
					EmptyView()
				} footer: {
					LNText(versionString)
				}
			}
		}
		let hasResults = searchText.isEmpty || searchTerms.contains { $0.matches(searchText) }
		
		return form.overlay {
			if hasResults == false {
				ZStack {
					Color(.systemGroupedBackground)
						.ignoresSafeArea()
					if #available(iOS 17, *) {
						ContentUnavailableView.search(text: searchText)
					}
				}
			}
		}
	}
	
	@ViewBuilder
	func popupSettings() -> some View {
		SearchAdaptingSection(searchText) { _ in
			Picker(selection: settings.$barStyle) {
				LNText("Default").tag(LNPopupBar.Style.default)
				LNText("Floating Compact").tag(LNPopupBar.Style.floatingCompact)
				LNText("Floating").tag(LNPopupBar.Style.floating)
				if !LNPopupSettingsHasOS26Glass() {
					LNText("Compact").tag(LNPopupBar.Style.compact)
					LNText("Prominent").tag(LNPopupBar.Style.prominent)
				}
			}
		} header: {
			LNText("Bar Style")
		}
		
		SearchAdaptingSection(searchText) { _ in
			Picker(selection: settings.$interactionStyle) {
				LNText("Automatic").tag(UIViewController.__PopupInteractionStyle.automatic)
			}
		} header: {
			LNText("Interaction Style")
		} footer: {
			LNText("Automatic interaction style, managed by the system.")
		}
		
		SearchAdaptingSection(searchText) { _ in
			Picker(selection: settings.$interactionStyle) {
				LNText("Default").tag(UIViewController.__PopupInteractionStyle.default)
				LNText("Snap").tag(UIViewController.__PopupInteractionStyle.snap)
				LNText("Drag").tag(UIViewController.__PopupInteractionStyle.drag)
				LNText("Scroll").tag(UIViewController.__PopupInteractionStyle.scroll)
				LNText("None").tag(UIViewController.__PopupInteractionStyle.none)
			}
		} footer: {
			LNText("Traditional interaction styles.")
		}
		
		SearchAdaptingPickerGroup(searchText, selection: settings.$blurEffectStyle) {
			PickerGroupContent {
				LNText("Default").tag(UIBlurEffect.Style.default)
			} footer: {
				LNText("Uses the default visual effect chosen by the system.")
			}
			if LNPopupSettingsHasOS26Glass() {
				PickerGroupContent {
					LNText("Glass").tag(UIBlurEffect.Style.glass)
					LNText("Clear Glass").tag(UIBlurEffect.Style.clearGlass)
					if #available(iOS 27, *) {
						LNText("Shiny Glass").tag(UIBlurEffect.Style.shinyGlass)
					}
				} footer: {
					LNText("Glass styles. Available in iOS 26 and later.")
				}
			}
			PickerGroupContent {
				LNText("Ultra Thin Material").tag(UIBlurEffect.Style.systemUltraThinMaterial)
				LNText("Thin Material").tag(UIBlurEffect.Style.systemThinMaterial)
				LNText("Material").tag(UIBlurEffect.Style.systemMaterial)
				LNText("Thick Material").tag(UIBlurEffect.Style.systemThickMaterial)
				LNText("Chrome Material").tag(UIBlurEffect.Style.systemChromeMaterial)
			} footer: {
				LNText("Blur material styles which automatically adapt to the user interface style. Available in iOS 13 and later.")
			}
			PickerGroupContent {
				LNText("Regular").tag(UIBlurEffect.Style.regular)
				LNText("Prominent").tag(UIBlurEffect.Style.prominent)
			} footer: {
				LNText("Blur styles which automatically show one of the traditional blur styles, depending on the user interface style. Available in iOS 10 and later.")
			}
			PickerGroupContent {
				LNText("Extra Light").tag(UIBlurEffect.Style.extraLight)
				LNText("Light").tag(UIBlurEffect.Style.light)
				LNText("Dark").tag(UIBlurEffect.Style.dark)
			} footer: {
				LNText("Traditional blur styles. Available in iOS 8 and later.")
			}
		} header: {
			LNText("Background Visual Effect")
		}
		
		SearchAdaptingPickerGroup(searchText, selection: settings.$closeButtonStyle) {
			PickerGroupContent {
				LNText("Default").tag(LNPopupCloseButton.Style.default)
			} footer: {
				LNText("Uses the default popup close button style chosen by the system.")
			}
			if #available(iOS 26.0, *) {
				PickerGroupContent {
					LNText("Glass").tag(LNPopupCloseButton.Style.glass)
					LNText("Clear Glass").tag(LNPopupCloseButton.Style.clearGlass)
					LNText("Prominent Glass").tag(LNPopupCloseButton.Style.prominentGlass)
					LNText("Prominent Clear Glass").tag(LNPopupCloseButton.Style.prominentClearGlass)
					LNText("Shiny Glass").tag(LNPopupCloseButton.Style.shinyGlass)
				} footer: {
					Text("Glass popup close buttons. Available in iOS 26 and later.")
				}
			}
			PickerGroupContent {
				LNText("Grabber").tag(LNPopupCloseButton.Style.grabber)
				LNText("Chevron").tag(LNPopupCloseButton.Style.chevron)
				if !LNPopupSettingsHasOS26Glass() {
					LNText("Round").tag(LNPopupCloseButton.Style.round)
				}
			} footer: {
				Text("Standard popup close buttons.")
			}
			
			PickerGroupContent {
				LNText("None").tag(LNPopupCloseButton.Style.none)
			} footer: {
				Text("No popup close button.")
			}
			
			if LNPopupSettingsHasOS26Glass() {
				PickerGroupContent {
					LNText("Round").tag(LNPopupCloseButton.Style.round)
				} footer: {
					Text("Deprecated popup close buttons.")
				}
			}
		} header: {
			LNText("Close Button Style")
		}
		
		SearchAdaptingSection(searchText) { _ in
			Picker(selection: settings.$closeButtonPositioning) {
				LNText("Default").tag(LNPopupCloseButton.Positioning.default)
				LNText("Leading").tag(LNPopupCloseButton.Positioning.leading)
				LNText("Center").tag(LNPopupCloseButton.Positioning.center)
				LNText("Trailing").tag(LNPopupCloseButton.Positioning.trailing)
			}
		} header: {
			LNText("Close Button Positioning")
		}
		
		SearchAdaptingSection(searchText) { _ in
			Picker(selection: settings.$progressViewStyle) {
				LNText("Default").tag(LNPopupBar.ProgressViewStyle.default)
				LNText("Top").tag(LNPopupBar.ProgressViewStyle.top)
				LNText("Bottom").tag(LNPopupBar.ProgressViewStyle.bottom)
				LNText("None").tag(LNPopupBar.ProgressViewStyle.none)
			}
		} header: {
			LNText("Progress View Style")
		}
		
		if #unavailable(iOS 27.0), LNPopupSettingsHasOS26Glass() {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Bar Shine", isOn: settings.$shineEnabled, searchString: searchText)
			} header: {
				LNText("Shine")
			} footer: {
				LNText("Enables popup bar shine in standard demo scenes.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Title & Subtitle Label Marquee", isOn: settings.$marqueeEnabled, searchString: searchText)
			if settings.marqueeEnabled {
				LNToggle("Coordinate Marquee Labels", isOn: settings.$marqueeCoordinationEnabled, searchString: searchText)
			}
		} header: {
			LNText("Marquee")
		}
		
		if !isLNPopupUIExample {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Longer Lorem Ipsum Titles", isOn: settings.$longerLoremIpsumTitles, searchString: searchText)
			} footer: {
				LNText("Sets popup bar titles to longer lorem ipsum strings in standard demo scenes.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Allow Indirect Pointer Interaction", isOn: settings.$enableIndirectPointerInteraction, searchString: searchText)
		} footer: {
			LNText("Enables indirect pointer (mouse) interactions.")
		}
		
		if !isLNPopupUIExample {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Open Over Split View Controller", isOn: settings.$enableOpenOverSplitView, searchString: searchText)
				LNToggle("Popup Bar Avoids Primary Column", isOn: settings.$enableAvoidPrimaryColumn, searchString: searchText)
			} header: {
				LNText("Split View Controllers")
			} footer: {
				LNText("Control how the popup bar and popup content display in split view controllers.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Popup Interaction Haptic Feedback", isOn: settings.$hapticFeedback, searchString: searchText)
		} header: {
			LNText("Haptic Feedback")
		} footer: {
			LNText("Enables haptic feedback when the user interacts with the popup.")
		}
		
		SearchAdaptingSection(searchText) { searchText in
			Picker(selection: settings.$transitionType) {
				ForEach(transitionTypes) { type in
					LNText(type.title).tag(type.id)
				}
				Divider()
				LNText("None").tag(999)
			} label: {
				LNText("Image Transition")
			}
			.pickerStyle(.menu)
			.tint(.secondary)
		} header: {
			LNText("Settings")
		} footer: {
			LNText("Enables or disables popup image open and close transitions in standard demo scenes.\n\(transitionTypeFooterDescription())")
		}
		
		if !LNPopupSettingsHasOS26Glass() {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Extend Bar Under Safe Area", isOn: settings.$extendBar, searchString: searchText)
			} footer: {
				if isLNPopupUIExample {
					LNText("Calls the `popupBarShouldExtendPopupBarUnderSafeArea()` modifier with a value of `true` in standard demo scenes.")
				} else {
					LNText("Sets the `shouldExtendPopupBarUnderSafeArea` property to `true` in standard demo scenes.")
				}
			}
		}
		
		if LNPopupSettingsHasOS26Glass() {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Inherit Bottom Bar Metrics", isOn: settings.$minimizationEnabled, searchString: searchText)
			} footer: {
				if isLNPopupUIExample {
					LNText("Enables inheriting bottom docking bar metrics for the popup bar, including minimization into tab bars.")
				} else {
					LNText("Enables inheriting bottom docking view metrics for the popup bar, including minimization into tab bars.")
				}
			}
			
			if #available(iOS 27.0, *), !isLNPopupUIExample {
				SearchAdaptingSection(searchText) { searchText in
					LNToggle("Tab Bars Adjust Layout", isOn: settings.$adjustsTabBarLayout, searchString: searchText)
				} footer: {
					LNText("Enables tab bar layout adjustment when a popup bar is presented.")
				}
			}
		}
		
		if UIDevice.current.userInterfaceIdiom == .pad {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Limit Width of Floating Bar", isOn: settings.$limitFloatingWidth, searchString: searchText)
			} footer: {
				LNText("Limits the width of a floating popup bar to a system-determined value in standard demo scenes.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Context Menu Interactions", isOn: settings.$contextMenu, searchString: searchText)
		} footer: {
			LNText("Enables popup bar context menu interaction in standard demo scenes.")
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Customizations", isOn: settings.$enableCustomizations, searchString: searchText)
		} footer: {
			LNText("Enables popup bar customizations in standard demo scenes.")
		}
		
		if isLNPopupUIExample {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("SwiftUI Titles", isOn: settings.$enableCustomLabels, searchString: searchText)
			} footer: {
				LNText("Enables the use of custom SwiftUI titles in standard demo scenes.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Custom Popup Bar", isOn: settings.$customPopupBar, searchString: searchText)
		} footer: {
			LNText("Enables a custom popup bar in standard demo scenes.")
		}
		
		if !isLNPopupUIExample {
			SearchAdaptingSection(searchText) { searchText in
				Picker(selection: settings.$useScrollingPopupContent) {
					LNText("Default").tag(0)
					
					LNText("Vertical Scroll").tag(10)
					LNText("Horizontal Scroll").tag(11)
					
					LNText("Paged (V) Scroll").tag(20)
					LNText("Paged (H) Scroll").tag(21)
					LNText("Paged (V + H) Scroll").tag(22)
					LNText("Paged (H + V) Scroll").tag(23)
					
					Divider()
					
					LNText("Map View").tag(100)
					
					Divider()
					
					LNText("Navigation Controller").tag(-10)
					LNText("Tab Bar Controller").tag(-11)
					
					Divider()
					
					LNText("Settings").tag(200)
				} label: {
					LNText("Popup Content")
				}
				.pickerStyle(.menu)
				.tint(.secondary)
			} footer: {
				switch settings.useScrollingPopupContent {
				case 10:
					LNText("Uses vertical scrolling popup content in standard demo scenes.")
				case 11:
					LNText("Uses horizontal scrolling popup content in standard demo scenes.")
					
				case 20, 21, 22, 23:
					LNText("Uses paged scrolling popup content in standard demo scenes.")
					
				case 100:
					LNText("Uses map view popup content in standard demo scenes.")
					
				case 200:
					LNText("Uses settings scrolling popup content in standard demo scenes.")
					
				default:
					LNText("Uses standard popup content in standard demo scenes.")
				}
			}
		}
	}
	
	@ViewBuilder
	func demoSceneSettings() -> some View {
#if !targetEnvironment(macCatalyst)
#if canImport(UIKit, _version: 9127.0.85)
		if #available(iOS 27.1, *) {
			SearchAdaptingSection(searchText) { searchText in
				deepSection(.duo)
			} header: {
				LNText("iPhone Duo")
			} footer: {
				LNText("Controls settings unique to iPhone Duo in standard demo scenes.")
			}
		}
#endif
#endif
		
		if #available(iOS 18.0, *), UIDevice.current.userInterfaceIdiom == .pad {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Tab \(isLNPopupUIExample ? "Views" : "Bar Controllers") Have Sidebars", isOn: settings.$tabBarHasSidebar, searchString: searchText)
			} footer: {
				LNText("Add support for sidebar to standard tab \(isLNPopupUIExample ? "view" : "bar controller") scenes.")
			}
		}
		
		if LNPopupSettingsHasOS26Glass() {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Disable Search Tabs", isOn: settings.$disableSearchTab, searchString: searchText)
			} footer: {
				LNText("Disables search tabs in Music scenes.")
			}
		}
		
		if #available(iOS 27.0, *) {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Prominent Search Tabs", isOn: settings.$enableProminentSearchTab, searchString: searchText)
			} footer: {
				LNText("Enables prominent search tabs in standard scenes on iOS 27.0 and above.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Hides Bottom Bar When Pushed", isOn: settings.$hideBottomBar, searchString: searchText)
		} footer: {
			if isLNPopupUIExample == false {
				LNText("Sets the `hidesBottomBarWhenPushed` property of pushed controllers in standard demo scenes.")
			} else {
				LNText("Hides the bottom bar when pushing in a NavigationStack in standard demo scenes.")
			}
		}
		
		if isLNPopupUIExample == false && !LNPopupSettingsHasOS26Glass() {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Disable Scroll Edge Appearance", isOn: settings.$disableScrollEdgeAppearance, searchString: searchText)
			} footer: {
				LNText("Disables the scroll edge appearance for system bars in standard demo scenes.")
			}
		}
		
		if !isLNPopupUIExample {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Invert Demo Scene Colors", isOn: settings.$invertDemoSceneColors, searchString: searchText)
			} footer: {
				LNText("Inverts random background colors in standard demo scenes.")
			}
		}
		
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Disable Demo Scene Colors", isOn: settings.$disableDemoSceneColors, searchString: searchText)
		} footer: {
			LNText("Disables random background colors in standard demo scenes.")
		}
		
		if isLNPopupUIExample {
			SearchAdaptingSection(searchText) { searchText in
				LNToggle("Use Funky Inherited Font", isOn: settings.$enableFunkyInheritedFont, searchString: searchText)
			} footer: {
				LNText("Enables an environment font that is inherited by the popup bar.")
			}
		}
	}
	
	@ViewBuilder
	func debugSettings() -> some View {
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Layout Debug", isOn: settings.$layoutDebug, searchString: searchText)
			LNToggle("Button Layout Debug", isOn: settings.$buttonLayoutDebug, searchString: searchText)
			LNToggle("Title Layout Debug", isOn: settings.$titleLayoutDebug, searchString: searchText)
			LNToggle("Hide Content View", isOn: settings.$hidePopupBarContentView, searchString: searchText)
			LNToggle("Hide Floating Shadow", isOn: settings.$hidePopupBarShadow, searchString: searchText)
			LNToggle("Slow Bar & Popup Transitions", isOn: settings.$enableSlowTransitionsDebug, searchString: searchText)
		} header: {
			LNText("Popup Bar Debug")
		}
	}
	
	@ViewBuilder
	func presentationSettings() -> some View {
#if !targetEnvironment(macCatalyst)
		SearchAdaptingSection(searchText) { searchText in
			LNToggle("Touch Visualizer", isOn: settings.$touchVisualizer, searchString: searchText)
		} footer: {
			LNText("Enables visualization of touches within the app, for demo purposes.")
		}
#endif
		
		LNToggle("Use Right-to-Left\nPseudolanguage With\nRight-to-Left Strings", isOn: settings.$forceRTL, searchString: searchText) {
			SettingsViewController.toggleRTL { accepted in
				guard accepted else {
					return
				}
				
				settings.forceRTL.toggle()
			}
		}
#if targetEnvironment(macCatalyst)
		.padding(.vertical, 6)
#endif
		
#if !targetEnvironment(macCatalyst)
		if "Scaling".matches(searchText) {
			NavigationLink {
				Form {
					Section {
						Picker(selection: settings.$debugScaling) {
							LNText("Default").tag(0.0)
						}
					} footer: {
						LNText("Uses the default scaling according to screen size and “Display Zoom” setting.")
					}
					
					Section {
						Picker(selection: settings.$debugScaling) {
							LNText("320").tag(320.0)
						}
					} footer: {
						LNText("Classic phones as well as “Larger Text” non-Max & non-Plus phones.")
					}
					
					Section {
						Picker(selection: settings.$debugScaling) {
							LNText("375").tag(375.0)
							LNText("390").tag(390.0)
							LNText("393").tag(393.0)
						}
					} footer: {
						LNText("Non-Max & non-Plus phones as well as “Larger Text” Max & Plus phones.")
					}
					
					Section {
						Picker(selection: settings.$debugScaling) {
							LNText("414").tag(414.0)
							LNText("428").tag(428.0)
							LNText("430").tag(430.0)
						}
					} footer: {
						LNText("Max & Plus phones.")
					}
				}.pickerStyle(.inline).navigationTitle(NSLocalizedString("Scaling", comment: "")).navigationBarTitleDisplayMode(.inline)
			} label: {
				HStack {
					LNText("Scaling")
					Spacer()
					LNText(settings.debugScaling == 0 ? "Default" : "\(String(format: "%.0f", settings.debugScaling))").foregroundColor(.secondary)
				}
			}
		}
#endif
	}
	
	@available(iOS 27.1, *) @ViewBuilder
	func iPhoneDuoSettings() -> some View {
		Section {
			LNMenuPicker("Vertical Bar Behavior", selection: settings.$duoVerticalBarBehavior) {
				LNText("Automatic").tag(UIVerticalBarBehavior.automatic.rawValue)
				LNText("Disabled").tag(UIVerticalBarBehavior.disabled.rawValue)
			}
			
			LNMenuPicker("Bar Button Item Axis Behavior", selection: settings.$duoBarButtonItemAxisBehavior) {
				LNText("Automatic").tag(UIBarButtonItem.AxisBehavior.automatic.rawValue)
				LNText("Horizontal Only").tag(UIBarButtonItem.AxisBehavior.horizontalOnly.rawValue)
				LNText("Vertical Preferred").tag(UIBarButtonItem.AxisBehavior.verticalPreferred.rawValue)
			}
		} header: {
			LNText("Container")
		}.tint(.secondary)
		
		Section {
			LNMenuPicker("Popup Content Vertical Bar Behavior", selection: settings.$duoPopupContentVerticalBarBehavior) {
				LNText("Automatic").tag(UIVerticalBarBehavior.automatic.rawValue)
				LNText("Disabled").tag(UIVerticalBarBehavior.disabled.rawValue)
			}.tint(.secondary)
			
			LNToggle("Embed Popup Content in Arrangement View", isOn: settings.$duoEmbedContentInArrangementView, searchString: searchText)
		} header: {
			LNText("Content")
		}
	}
}

extension View {
	@ViewBuilder
	func searchable<S: StringProtocol>(text: Binding<String>, prompt: S) -> some View {
		modifier(SettingsSearchableModifier(text: text, prompt: prompt))
	}
}

struct SettingsSearchableModifier<S: StringProtocol>: ViewModifier {
	let text: Binding<String>
	let prompt: S
	
	@FocusState var isFocused: Bool
	
	func body(content: Content) -> some View {
#if targetEnvironment(macCatalyst)
		content
			.environment(\.isSearching, isFocused || !text.wrappedValue.isEmpty)
			.environment(\.dismissSearch, EnvironmentValues._DismissSearchAction(identifier: "settings") {
				isFocused = false
			})
			.safeAreaBar(edge: .top) {
				HStack(spacing: 6) {
					Image(systemName: "magnifyingglass")
						.padding(.leading, 12)
						.foregroundStyle(.secondary)
					TextField(text: text) {
						Text(prompt)
							.foregroundStyle(Color.secondary)
					}
					.focused($isFocused)
					if !text.wrappedValue.isEmpty {
						Button {
							text.wrappedValue = ""
						} label: {
							Image(systemName: "xmark.circle.fill")
								.padding(.trailing, 12)
						}
						.buttonStyle(.borderless)
						.tint(.primary)
						.transition(.scale(scale: 0.8).combined(with: .opacity).animation(.interactiveSpring))
					}
				}
				.fontWeight(.medium)
				.frame(height: 36)
				.glassEffect()
				.padding(.horizontal, 16)
				.padding(.vertical, 8)
		}
#else
		if #available(iOS 26, *), LNPopupSettingsHasOS26Glass() {
			content.searchable(text: text, placement: .toolbar, prompt: prompt)
				.searchPresentationToolbarBehavior(.avoidHidingContent)
		} else {
			content.searchable(text: text, placement: .navigationBarDrawer(displayMode: .always), prompt: prompt)
		}
#endif
	}
}

struct ToolbarLabelStyle: LabelStyle {
	let done: Bool
	
	func makeBody(configuration: Configuration) -> some View {
		if #available(iOS 26, *) {
			Label(configuration)
		} else {
			Label(configuration)
				.labelStyle(.titleOnly)
				.foregroundStyle(.tint)
				.bold(done)
		}
	}
}

extension LabelStyle where Self == ToolbarLabelStyle {
	static var toolbar: Self { .init(done: false) }
	static var toolbarDone: Self { .init(done: true) }
}

struct SettingsView : View {
	@State private var searchText = ""
	
	@AppStorage(.forceRTL) var forceRTL: Bool = false
	@AppStorage(.marqueeEnabled, store: .settings) var marqueeEnabled: Bool = false
	
	let onDismiss: (() -> ())?
	
	init(onDismiss: (() -> ())? = nil) {
		self.onDismiss = onDismiss
	}
	
	@ViewBuilder
	var body: some View {
		ZStack {
			SettingsForm(searchText: $searchText, onDismiss: onDismiss)
		}
		.navigationTitle(NSLocalizedString("Settings", comment: ""))
		.searchable(text: $searchText, prompt: NSLocalizedString("Search", comment: ""))
		.navigationBarTitleDisplayMode(.inline)
		.navigationDestination(for: SettingsPage.self) { page in
			SettingsForm(searchText: $searchText, onDismiss: onDismiss, page: page)
				.searchable(text: $searchText, prompt: NSLocalizedString("Search", comment: ""))
		}
	}
}

struct SettingsSidebarToggleRemovalModifier: ViewModifier {
	func body(content: Content) -> some View {
		if #available(iOS 17, *) {
			content
				.toolbar(removing: .sidebarToggle)
		} else {
			content
		}
	}
}

struct SettingsSplitView : View {
	@Binding var selection: SettingsPage?
	@Binding var detailPath: [SettingsPage]
	let onDismiss: (() -> ())?
	
	@State private var searchText = ""
	@State private var selectionBeforeSearch: SettingsPage?
	@State private var columnVisibility = NavigationSplitViewVisibility.all
	
	var form: SettingsForm {
		SettingsForm(searchText: $searchText, onDismiss: onDismiss)
	}
	
	var matchingPages: [SettingsPage] {
		let form = form
		return SettingsPage.allCases.filter { $0.parent == nil && form.pageMatchesSearch($0) }
	}
	
	var body: some View {
		let form = form
		let matchingPages = matchingPages
		
		NavigationSplitView(columnVisibility: $columnVisibility) {
			List(selection: $selection) {
				Section {
					ForEach(matchingPages) { page in
						NavigationLink(value: page) {
							form.pageLabel(page)
						}
					}
				} footer: {
					if searchText.isEmpty {
						Text(form.versionString)
					}
				}
			}
			.listStyle(.sidebar)
			.navigationTitle(NSLocalizedString("Settings", comment: ""))
			.searchable(text: $searchText, placement: .sidebar, prompt: NSLocalizedString("Search", comment: ""))
			.modifier(SettingsSidebarToggleRemovalModifier())
		} detail: {
			NavigationStack(path: $detailPath) {
				Group {
					if let selection, matchingPages.contains(selection) {
						SettingsForm(searchText: $searchText, onDismiss: onDismiss, page: selection)
					} else {
						ZStack {
							Color(.systemGroupedBackground)
								.ignoresSafeArea()
							if #available(iOS 17, *), searchText.isEmpty == false {
								ContentUnavailableView.search(text: searchText)
							}
						}
						.toolbar {
							form.settingsToolbar()
						}
					}
				}
				.navigationDestination(for: SettingsPage.self) { page in
					SettingsForm(searchText: $searchText, onDismiss: onDismiss, page: page)
				}
			}
		}
		.navigationSplitViewStyle(.balanced)
		.onChange(of: selection) { selection in
			if let page = detailPath.first, page.parent != selection {
				detailPath = []
			}
		}
		.onChange(of: columnVisibility) { visibility in
			if visibility != .all {
				columnVisibility = .all
			}
		}
		.onAppear {
			if selection == nil {
				selection = .popupBars
			}
		}
		.onChange(of: searchText) { searchText in
			if searchText.isEmpty {
				if let selectionBeforeSearch {
					selection = selectionBeforeSearch
				}
				selectionBeforeSearch = nil
				return
			}
			
			if selectionBeforeSearch == nil {
				selectionBeforeSearch = selection
			}
			
			let matchingPages = self.matchingPages
			if let selection, matchingPages.contains(selection) {
				return
			}
			if let first = matchingPages.first {
				selection = first
			}
		}
	}
}

class SettingsViewController: UIHostingController<SettingsNavView> {
	required init() {
		weak var weakSelf: SettingsViewController?
		
		super.init(rootView: SettingsNavView {
			weakSelf?.presentingViewController?.dismiss(animated: true)
		})
		
		weakSelf = self
		sharedInit()
	}
	
	required init?(coder aDecoder: NSCoder) {
		weak var weakSelf: SettingsViewController?
		
		super.init(coder: aDecoder, rootView: SettingsNavView {
			weakSelf?.presentingViewController?.dismiss(animated: true)
		})
		
		weakSelf = self
		sharedInit()
	}
	
	func sharedInit() {
#if targetEnvironment(macCatalyst)
		let width: CGFloat = 320
#else
		let width: CGFloat = 375
#endif
		
		self.preferredContentSize = CGSize(width: width, height: 600)

#if targetEnvironment(macCatalyst)
		view.backgroundColor = .clear
#endif
	}
	
	enum ResetAlertChoice {
		case cancelled
		case resetWithoutRestart
		case reset
	}
	
	class func alertRestartNeeded(allowSafeReset: Bool, completion: @escaping (ResetAlertChoice) -> ()) {
		let alertController = UIAlertController(title: NSLocalizedString("Restart Required", comment: ""), message: NSLocalizedString("Changing some settings requires exiting the app and restarting it.", comment: ""), preferredStyle: .alert)
		alertController.view.tintColor = .systemBlue
		if #available(iOS 16.0, *) {
			alertController.severity = .critical
		}
		alertController.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: { _ in
			completion(.cancelled)
		}))
		if allowSafeReset {
			alertController.addAction(UIAlertAction(title: NSLocalizedString("Reset Without Exiting", comment: ""), style: .default, handler: { _ in
				completion(.resetWithoutRestart)
			}))
		}
		alertController.addAction(UIAlertAction(title: NSLocalizedString("Exit", comment: ""), style: .destructive, handler: { _ in
			completion(.reset)
			UserDefaults.settings.synchronize()
			exit(0)
		}))
		
		let window = UIWindow.value(forKey: "keyWindow") as! UIWindow
		var controller = window.rootViewController!
		while controller.presentedViewController != nil {
			controller = controller.presentedViewController!
		}
		controller.present(alertController, animated: true)
	}
	
	class func setRTL() {
		UserDefaults.standard.set(true, forKey: "AppleTextDirection")
		UserDefaults.standard.set(true, forKey: "NSForceRightToLeftWritingDirection")
		UserDefaults.standard.set(true, forKey: "NSForceRightToLeftLocalizedStrings")
		UserDefaults.standard.synchronize()
	}
	
	class func resetRTL() {
		UserDefaults.standard.removeObject(forKey: "AppleTextDirection")
		UserDefaults.standard.removeObject(forKey: "NSForceRightToLeftWritingDirection")
		UserDefaults.standard.removeObject(forKey: "NSForceRightToLeftLocalizedStrings")
		UserDefaults.standard.synchronize()
	}
	
	class func toggleRTL(completion: @escaping (Bool) -> ()) {
		alertRestartNeeded(allowSafeReset: false) { response in
			guard response == .reset else {
				completion(false)
				return
			}
			
			completion(true)
			
			let wantsRTL = UserDefaults.standard.bool(forKey: .forceRTL)
			if wantsRTL {
				setRTL()
			} else {
				resetRTL()
			}
		}
	}
	
	class func reset() {
		let actualReset: (Bool) -> () = { includeRTL in
			if includeRTL {
				UserDefaults.standard.removeObject(forKey:	.forceRTL)
				resetRTL()
			}
			
			UserDefaults.settings.removeObject(forKey: .debugScaling)
			
			let settingsToRemove: [PopupSetting] = [.barStyle, .interactionStyle, .closeButtonStyle, .closeButtonPositioning, .progressViewStyle, .enableCustomizations, .disableScrollEdgeAppearance, .touchVisualizerEnabled, .customBarEverywhereEnabled, .contextMenuEnabled, .barHideContentView, .barHideShadow, .barEnableLayoutDebug, .barEnableButtonLayoutDebug, .barEnableTitleLayoutDebug, .enableSlowTransitionsDebug, .invertDemoSceneColors, .longerLoremIpsumTitles, .disableDemoSceneColors, .enableFunkyInheritedFont, .marqueeEnabled, .enableCustomLabels, .useScrollingPopupContent, .limitFloatingWidth, .tabBarHasSidebar, .transitionType, .extendBar, .hidesBottomBarWhenPushed, .hapticFeedbackEnabled, .marqueeCoordinationEnabled, .shineEnabled, .minimizationEnabled, .disableSearchTab, .enableProminentSearchTab, .adjustsTabBarLayout, .enableOpenOverSplitView, .enableAvoidPrimaryColumn, .enableIndirectPointerInteraction, .duoVerticalBarBehavior, .duoPopupContentVerticalBarBehavior, .duoBarButtonItemAxisBehavior, .duoEmbedContentInArrangementView]
			for key in settingsToRemove {
				UserDefaults.settings.removeObject(forKey: key)
			}
			
			UserDefaults.settings.set(0xffff, forKey: .visualEffectViewBlurEffect)
		}
		
		if UserDefaults.standard.bool(forKey: .forceRTL) {
			alertRestartNeeded(allowSafeReset: true) { response in
				guard response != .cancelled else {
					return
				}
				
				actualReset(response == .reset)
			}
		} else {
			actualReset(false)
		}
	}
	
	@IBAction func reset() {
		SettingsViewController.reset()
	}
}

@available(iOS 16.0, *)
struct SettingsNavView: View {
	let onDismiss: (() -> ())?
	
	init(onDismiss: (() -> ())? = nil) {
		self.onDismiss = onDismiss
	}
	
	@Environment(\.horizontalSizeClass) private var horizontalSizeClass
	@Environment(\.dismiss) private var dismiss
	@State private var selection: SettingsPage?
	@State private var path: [SettingsPage] = []
	@State private var detailPath: [SettingsPage] = []

	var body: some View {
		let onDismiss = onDismiss ?? { dismiss() }

#if targetEnvironment(macCatalyst)
		SettingsView(onDismiss: onDismiss)
#else
		Group {
			if horizontalSizeClass == .compact {
				NavigationStack(path: $path) {
					SettingsView(onDismiss: onDismiss)
				}
			} else {
				SettingsSplitView(selection: $selection, detailPath: $detailPath, onDismiss: onDismiss)
			}
		}
		.onChange(of: horizontalSizeClass) { horizontalSizeClass in
			if horizontalSizeClass == .compact {
				path = (selection.map { [$0] } ?? []) + detailPath
			} else if let page = path.first {
				selection = page
				detailPath = Array(path.dropFirst())
			}
		}
		.onChange(of: path) { path in
			if let page = path.first {
				selection = page
			}
			detailPath = Array(path.dropFirst())
		}
#endif
	}
}

#if targetEnvironment(macCatalyst)
extension EnvironmentValues {
	struct _DismissSearchAction: Equatable {
		let identifier: String
		let callback: () -> Void
		
		static func == (lhs: borrowing Self, rhs: borrowing Self) -> Bool {
			return lhs.identifier == rhs.identifier
		}
		
		static
		var empty: _DismissSearchAction {
			_DismissSearchAction(identifier: "empty", callback: {})
		}
		
		func callAsFunction() {
			callback()
		}
	}
	
	@Entry var isSearching: Bool = false
	@Entry var dismissSearch: _DismissSearchAction = .empty
}
#else
fileprivate struct LivePreviewTopBar<C: View, H: View>: View {
	let wantsPreview: Bool
	let wantsPinnedPreview: Bool
	let content: C
	let previewContent: H
	
	@Environment(\.horizontalSizeClass) var horizontalSizeClass
	
	init(wantsPreview: Bool, wantsPinnedPreview: Bool, @ViewBuilder content: () -> C, @ViewBuilder previewContent: () -> H) {
		self.wantsPreview = wantsPreview
		self.wantsPinnedPreview = wantsPinnedPreview
		self.content = content()
		self.previewContent = previewContent()
	}
	
	@State var innerSafeAreaInsets = EdgeInsets()
	@State var innerContentMargins: EdgeInsets?
	
	var body: some View {
		if #available(iOS 26.0, *) {
			content
				.safeAreaBar(edge: .top) {
					if wantsPreview, wantsPinnedPreview {
						previewContent
							.frame(height: livePreviewHeight)
							.cornerRadius(26)
							.padding(.vertical)
							.onGeometryChange(for: EdgeInsets.self) { proxy in
								return proxy.safeAreaInsets
							} action: { safeAreaInsets in
								innerSafeAreaInsets = safeAreaInsets
							}
						//SwiftUI is a buggy retarded mess #1
							.padding(.trailing, /*innerSafeAreaInsets.leading > 20 && innerSafeAreaInsets.trailing == 0 ? 20*/ innerContentMargins?.trailing ?? 0/* : 0*/)
					}
				}
			//SwiftUI is a buggy retarded mess #2
				.safeAreaPadding(.leading, horizontalSizeClass == .regular ? 20 : nil)
				.onGeometryChange(for: EdgeInsets?.self) { proxy in
					if #available(anyAppleOS 27.1, *) {
						return proxy.contentMargins(for: .container)
					} else {
						return nil
					}
				} action: { contentMargins in
					innerContentMargins = contentMargins
				}
		} else {
			content
		}
	}
}
#endif

#else

struct NoSettingsView : View {
	let onDismiss: (() -> ())?
	@Environment(\.presentationMode) var presentationMode
	
	init(onDismiss: (() -> ())? = nil) {
		self.onDismiss = onDismiss
	}
	
	var body: some View {
		Text("No Settings")
			.fontWeight(.semibold)
			.foregroundStyle(.secondary)
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			.background(Color(UIColor.systemGroupedBackground))
			.navigationTitle("Settings")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .confirmationAction) {
					Button("Done") {
						if let onDismiss {
							onDismiss()
						} else {
							self.presentationMode.wrappedValue.dismiss()
						}
					}
				}
			}
	}
}

class SettingsViewController: UIHostingController<NoSettingsView> {
	required init?(coder aDecoder: NSCoder) {
		weak var weakSelf: SettingsViewController?
		
		super.init(coder: aDecoder, rootView: NoSettingsView(onDismiss: {
			weakSelf?.presentingViewController?.dismiss(animated: true)
		}))
		
		weakSelf = self
	}
}

#endif

@MainActor
extension UIVisualEffect {
	fileprivate
	static
	var currentPopupBlurEffectStyleOverride: Int? {
		guard let rawValue = UserDefaults.settings.object(forKey: .visualEffectViewBlurEffect) as? Int, rawValue != UIBlurEffect.Style.default.rawValue else {
			return nil
		}
		
		return rawValue
	}
	
	static
	var currentPopupBackground: UIBlurEffect? {
		guard let rawValue = currentPopupBlurEffectStyleOverride, rawValue >= 0, let style = UIBlurEffect.Style(rawValue: rawValue) else {
			return nil
		}
		
		return UIBlurEffect(style: style)
	}
	
	static
	var currentPopupFloatingBackground: UIVisualEffect? {
		guard let rawValue = currentPopupBlurEffectStyleOverride else {
			return nil
		}
		
		if rawValue == UIBlurEffect.Style.shinyGlass.rawValue {
			guard #available(iOS 27.0, *) else {
				return nil
			}
			
			let glassEffect = UIGlassEffect.shiny
			glassEffect.isInteractive = true
			return glassEffect
		}
		
		if rawValue < 0 {
			guard #available(iOS 26.0, *), LNPopupSettingsHasOS26Glass(), let style = UIGlassEffect.Style(rawValue: abs(rawValue) - 1) else {
				return nil
			}
			
			let glassEffect = UIGlassEffect(style: style)
			glassEffect.isInteractive = true
			return glassEffect
		}
		
		return currentPopupBackground
	}
}

@_cdecl("PopupSettingsCurrentBackgroundEffect") @MainActor
func __PopupSettingsCurrentBackgroundEffect() -> UIBlurEffect? {
	UIVisualEffect.currentPopupBackground
}

@_cdecl("PopupSettingsCurrentFloatingBackgroundEffect") @MainActor
func __PopupSettingsCurrentFloatingBackgroundEffect() -> UIVisualEffect? {
	UIVisualEffect.currentPopupFloatingBackground
}
