//
//  SettingKeys.h
//  LNPopupSettings
//
//  Created by Léo Natan on 2023-12-15.
//  Copyright © 2023-2024 Léo Natan. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NSString* PopupSetting NS_TYPED_EXTENSIBLE_ENUM;

extern PopupSetting const PopupSettingBarStyle;
extern PopupSetting const PopupSettingInteractionStyle;
extern PopupSetting const PopupSettingProgressViewStyle;
extern PopupSetting const PopupSettingCloseButtonStyle;
extern PopupSetting const PopupSettingCloseButtonPositioning;
extern PopupSetting const PopupSettingMarqueeEnabled;
extern PopupSetting const PopupSettingMarqueeCoordinationEnabled;
extern PopupSetting const PopupSettingHapticFeedbackEnabled;
extern PopupSetting const PopupSettingTransitionType;
extern PopupSetting const PopupSettingExtendBar;
extern PopupSetting const PopupSettingDisableScrollEdgeAppearance;
extern PopupSetting const PopupSettingVisualEffectViewBlurEffect;
extern PopupSetting const PopupSettingShineEnabled;
extern PopupSetting const PopupSettingLimitFloatingWidth;
extern PopupSetting const PopupSettingMinimizationEnabled;
extern PopupSetting const PopupSettingAdjustsTabBarLayout;
extern PopupSetting const PopupSettingEnableIndirectPointerInteraction;
extern PopupSetting const PopupSettingEnableOpenOverSplitView;
extern PopupSetting const PopupSettingEnableAvoidPrimaryColumn;

extern PopupSetting const PopupSettingEnableCustomizations;
extern PopupSetting const PopupSettingHidesBottomBarWhenPushed;
extern PopupSetting const PopupSettingCustomBarEverywhereEnabled;
extern PopupSetting const PopupSettingContextMenuEnabled;
extern PopupSetting const PopupSettingBarHideContentView;
extern PopupSetting const PopupSettingBarHideShadow;
extern PopupSetting const PopupSettingBarEnableLayoutDebug;
extern PopupSetting const PopupSettingBarEnableTitleLayoutDebug;
extern PopupSetting const PopupSettingBarEnableButtonLayoutDebug;
extern PopupSetting const PopupSettingEnableSlowTransitionsDebug;
extern PopupSetting const PopupSettingForceRTL;
extern PopupSetting const PopupSettingDebugScaling;

extern PopupSetting const PopupSettingTabBarHasSidebar;
extern PopupSetting const PopupSettingInvertDemoSceneColors;
extern PopupSetting const PopupSettingDisableDemoSceneColors;
extern PopupSetting const PopupSettingLongerLoremIpsumTitles;
extern PopupSetting const PopupSettingEnableFunkyInheritedFont;
extern PopupSetting const PopupSettingDisableSearchTab;
extern PopupSetting const PopupSettingEnableProminentSearchTab;
extern PopupSetting const PopupSettingUseScrollingPopupContent;
extern PopupSetting const PopupSettingEnableCustomLabels;

extern PopupSetting const PopupSettingTouchVisualizerEnabled;

extern PopupSetting const PopupSettingDuoBarButtonItemAxisBehavior;
extern PopupSetting const PopupSettingDuoVerticalBarBehavior;
extern PopupSetting const PopupSettingDuoPopupContentVerticalBarBehavior;
extern PopupSetting const PopupSettingDuoEmbedContentInArrangementView;

UIBlurEffect* _Nullable PopupSettingsCurrentBackgroundEffect(void) NS_REFINED_FOR_SWIFT;
UIVisualEffect* _Nullable PopupSettingsCurrentFloatingBackgroundEffect(void) NS_REFINED_FOR_SWIFT;

@interface NSUserDefaults (LNPopupSettings)

@property (class, nonatomic, strong, readonly) NSUserDefaults* settingDefaults NS_SWIFT_NAME(settings);

@end

@interface NSNotificationCenter (LNPopupSettings)

- (id<NSObject>)addMainQueueObserverForName:(nullable NSNotificationName)name object:(nullable id)obj usingBlock:(void (^)(NSNotification * _Nonnull))block NS_SWIFT_UI_ACTOR;

@end

extern BOOL LNPopupSettingsHasOS26Glass(void);
extern BOOL LNPopupSettingsIsCatalyst(void);

extern UIButton* LNPopupShinyButton(void) API_AVAILABLE(ios(26.0));

NS_ASSUME_NONNULL_END
