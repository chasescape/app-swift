//
//  IntentProvider.swift
//  Hamster
//
//  Created by morse on 2023/9/25.
//

import AppIntents

@available(iOS 16.0, *)
struct IntentProvider: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    return [
      AppShortcut(intent: RimeSyncIntent(), phrases: ["RIME Sync in ${applicationName}", "在${applicationName}中进行RIME同步"]),
      AppShortcut(intent: RimeDeployIntent(), phrases: ["RIME Deploy in ${applicationName}", "在${applicationName}中重新部署RIME"]),
    ]
  }
}
