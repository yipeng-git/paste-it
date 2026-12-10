"""Traditional Chinese and Korean translations."""

from __future__ import annotations

BATCH_CJK_LANGS = ("zh-Hant", "ko")

BATCH_CJK: dict[str, dict[str, str]] = {
    "filter.all": {"zh-Hant": "所有類型", "ko": "모든 유형"},
    "filter.text": {"zh-Hant": "文字", "ko": "텍스트"},
    "filter.number": {"zh-Hant": "數字", "ko": "숫자"},
    "filter.link": {"zh-Hant": "連結", "ko": "링크"},
    "filter.image": {"zh-Hant": "圖片", "ko": "이미지"},
    "filter.file": {"zh-Hant": "檔案", "ko": "파일"},
    "filter.byType": {"zh-Hant": "依類型篩選", "ko": "유형별 필터"},
    "filter.clear": {"zh-Hant": "清除類型篩選", "ko": "유형 필터 지우기"},
    "tab.default": {"zh-Hant": "預設", "ko": "기본"},
    "tab.pinned": {"zh-Hant": "已釘選", "ko": "고정됨"},
    "tab.folder": {"zh-Hant": "檔案夾", "ko": "폴더"},
    "clipType.text": {"zh-Hant": "文字", "ko": "텍스트"},
    "clipType.richText": {"zh-Hant": "富文字", "ko": "서식 있는 텍스트"},
    "clipType.html": {"zh-Hant": "HTML", "ko": "HTML"},
    "clipType.image": {"zh-Hant": "圖片", "ko": "이미지"},
    "clipType.file": {"zh-Hant": "檔案", "ko": "파일"},
    "clipType.url": {"zh-Hant": "連結", "ko": "링크"},
    "clipType.mixed": {"zh-Hant": "混合", "ko": "혼합"},
    "clipType.folder": {"zh-Hant": "檔案夾", "ko": "폴더"},
    "clipType.empty": {"zh-Hant": "空白", "ko": "비어 있음"},
    "clipPreview.oneCharacter": {"zh-Hant": "1 個字元", "ko": "글자 1개"},
    "clipPreview.characters": {"zh-Hant": "%lld 個字元", "ko": "글자 %lld개"},
    "keepHistory.oneDay": {"zh-Hant": "1 天", "ko": "1일"},
    "keepHistory.oneWeek": {"zh-Hant": "1 週", "ko": "1주"},
    "keepHistory.oneMonth": {"zh-Hant": "1 個月", "ko": "1개월"},
    "keepHistory.forever": {"zh-Hant": "永久", "ko": "영구"},
    "stack.fifo": {"zh-Hant": "先進先出", "ko": "선입선출"},
    "stack.lifo": {"zh-Hant": "後進先出", "ko": "후입선출"},
    "stack.fifoHelp": {
        "zh-Hant": "依複製順序。點一下以反轉。",
        "ko": "복사한 순서입니다. 클릭하여 순서를 바꿉니다.",
    },
    "stack.lifoHelp": {
        "zh-Hant": "最新的優先。點一下改為複製順序。",
        "ko": "최신 항목이 먼저입니다. 클릭하여 복사 순서로 바꿉니다.",
    },
    "stack.paste": {"zh-Hant": "貼上", "ko": "붙여넣기"},
    "stack.open": {"zh-Hant": "打開貼上堆疊", "ko": "붙여넣기 스택 열기"},
    "stack.close": {"zh-Hant": "關閉貼上堆疊", "ko": "붙여넣기 스택 닫기"},
    "stack.title": {"zh-Hant": "堆疊", "ko": "스택"},
    "stack.statusWithCount": {"zh-Hant": "堆疊 · %lld", "ko": "스택 · %lld"},
    "stack.collecting": {"zh-Hant": "收集中", "ko": "수집 중"},
    "stack.closeHelp": {"zh-Hant": "關閉貼上堆疊 (⇧⌘C)", "ko": "붙여넣기 스택 닫기(⇧⌘C)"},
    "stack.pasteNext": {"zh-Hant": "⌘V 貼上下一項", "ko": "⌘V로 다음 항목 붙여넣기"},
    "stack.emptyTitle": {"zh-Hant": "複製內容以填入堆疊", "ko": "복사하여 스택을 채우세요"},
    "stack.emptySubtitle": {"zh-Hant": "然後在任意 App 中按 ⌘V", "ko": "이후 원하는 App에서 ⌘V"},
    "stack.accessibilityHint": {
        "zh-Hant": "請允許「輔助使用」，⌘V 才能推進堆疊",
        "ko": "⌘V로 스택을 진행하려면 손쉬운 사용을 허용하세요",
    },
    "stack.resizeHelp": {"zh-Hant": "拖曳以調整高度", "ko": "드래그하여 높이 조절"},
    "stack.moveToNext": {"zh-Hant": "移到下一項", "ko": "다음으로 이동"},
    "stack.delete": {"zh-Hant": "刪除", "ko": "삭제"},
    "menu.openPaste": {"zh-Hant": "打開剪貼簿", "ko": "클립보드 열기"},
    "menu.clearStack": {"zh-Hant": "清空貼上堆疊", "ko": "붙여넣기 스택 비우기"},
    "menu.pastePlain": {"zh-Hant": "以純文字貼上", "ko": "서식 없이 붙여넣기"},
    "menu.pauseCapture": {"zh-Hant": "暫停擷取", "ko": "캡처 일시 정지"},
    "menu.resumeCapture": {"zh-Hant": "恢復擷取", "ko": "캡처 재개"},
    "menu.mcp": {"zh-Hant": "MCP", "ko": "MCP"},
    "menu.copyMcpURL": {"zh-Hant": "複製 MCP 網址", "ko": "MCP URL 복사"},
    "menu.preferences": {"zh-Hant": "設定…", "ko": "환경설정…"},
    "menu.checkUpdates": {"zh-Hant": "檢查更新項目…", "ko": "업데이트 확인…"},
    "menu.quit": {"zh-Hant": "結束 Paste It", "ko": "Paste It 종료"},
    "menu.more": {"zh-Hant": "更多", "ko": "더 보기"},
    "menu.statusTooltip": {
        "zh-Hant": "Paste It — 按住 ⌘C / ⌘V 可預覽按鍵",
        "ko": "Paste It — ⌘C / ⌘V를 누르고 있으면 키가 표시됩니다",
    },
    "menu.statusClickHint": {
        "zh-Hant": "左鍵：時間軸 · 右鍵：選單",
        "ko": "왼쪽 클릭: 타임라인 · 오른쪽 클릭: 메뉴",
    },
    "timeline.clearFilter": {"zh-Hant": "清除篩選", "ko": "필터 지우기"},
    "timeline.selectedCount": {
        "zh-Hant": "已選取 %lld 項 — 按 Return 貼上",
        "ko": "%lld개 선택됨 — Return으로 붙여넣기",
    },
    "timeline.newFolder": {"zh-Hant": "新增檔案夾", "ko": "새 폴더"},
    "timeline.newFolderHelp": {"zh-Hant": "新增檔案夾", "ko": "새 폴더"},
    "timeline.search": {"zh-Hant": "搜尋 (⌘F)", "ko": "검색(⌘F)"},
    "timeline.searchHistory": {"zh-Hant": "搜尋歷史記錄", "ko": "기록 검색"},
    "timeline.noMatch": {"zh-Hant": "沒有符合的項目", "ko": "일치하는 항목 없음"},
    "timeline.noTypeInPinned": {
        "zh-Hant": "「已釘選」中沒有 %@ 類型的項目",
        "ko": "고정됨에 %@ 항목이 없습니다",
    },
    "timeline.noTypeInFolder": {
        "zh-Hant": "此檔案夾中沒有 %@ 類型的項目",
        "ko": "이 폴더에 %@ 항목이 없습니다",
    },
    "timeline.noType": {
        "zh-Hant": "沒有 %@ 類型的項目",
        "ko": "%@ 항목이 없습니다",
    },
    "timeline.emptyDefault": {
        "zh-Hant": "複製一些內容以建立剪貼簿歷史記錄",
        "ko": "무엇이든 복사하여 클립보드 기록을 쌓아 보세요",
    },
    "timeline.emptyPinned": {
        "zh-Hant": "釘選項目以永久保留在此",
        "ko": "항목을 고정하면 여기에 계속 남습니다",
    },
    "timeline.emptyFolder": {
        "zh-Hant": "從快捷選單將項目加入此檔案夾",
        "ko": "우클릭 메뉴에서 이 폴더에 항목을 추가하세요",
    },
    "timeline.unpin": {"zh-Hant": "取消釘選", "ko": "고정 해제"},
    "timeline.pin": {"zh-Hant": "釘選", "ko": "고정"},
    "timeline.addToFolder": {"zh-Hant": "加入檔案夾", "ko": "폴더에 추가"},
    "timeline.removeFromFolder": {"zh-Hant": "從檔案夾移除", "ko": "폴더에서 제거"},
    "timeline.delete": {"zh-Hant": "刪除", "ko": "삭제"},
    "timeline.removeFromFolderAction": {"zh-Hant": "從檔案夾移除", "ko": "폴더에서 제거"},
    "timeline.copy": {"zh-Hant": "複製到剪貼簿", "ko": "클립보드에 복사"},
    "timeline.copyPlain": {"zh-Hant": "以純文字複製", "ko": "일반 텍스트로 복사"},
    "timeline.edit": {"zh-Hant": "編輯", "ko": "편집"},
    "timeline.cancel": {"zh-Hant": "取消", "ko": "취소"},
    "timeline.create": {"zh-Hant": "建立", "ko": "만들기"},
    "settings.tab.about": {"zh-Hant": "關於", "ko": "정보"},
    "settings.tab.general": {"zh-Hant": "一般", "ko": "일반"},
    "settings.tab.privacy": {"zh-Hant": "隱私權", "ko": "개인정보 보호"},
    "settings.tab.folders": {"zh-Hant": "檔案夾", "ko": "폴더"},
    "settings.tab.stack": {"zh-Hant": "貼上堆疊", "ko": "붙여넣기 스택"},
    "settings.tab.storage": {"zh-Hant": "儲存空間", "ko": "저장 공간"},
    "settings.version": {"zh-Hant": "Paste It %@ (%@)", "ko": "Paste It %@ (%@)"},
    "settings.aboutBlurb": {
        "zh-Hant": "Paste It 是本地優先的剪貼簿管理工具，歷史記錄僅保存在這台 Mac。",
        "ko": "Paste It은 로컬 우선 클립보드 관리 앱입니다. 기록은 이 Mac에만 저장됩니다.",
    },
    "settings.versionLabel": {"zh-Hant": "版本", "ko": "버전"},
    "settings.showTutorial": {"zh-Hant": "顯示教學課程…", "ko": "튜토리얼 보기…"},
    "settings.whatsNew": {"zh-Hant": "新功能…", "ko": "새로운 기능…"},
    "settings.checkingUpdates": {"zh-Hant": "正在檢查更新項目…", "ko": "업데이트 확인 중…"},
    "settings.pauseCapture": {"zh-Hant": "暫停剪貼簿擷取", "ko": "클립보드 캡처 일시 정지"},
    "settings.pastePlainDefault": {
        "zh-Hant": "預設以純文字貼上",
        "ko": "기본적으로 일반 텍스트로 붙여넣기",
    },
    "settings.plainTextFootnote": {
        "zh-Hant": "⌃⌘V 會貼上一次純文字，然後還原原本的剪貼簿內容（自動貼上需要「輔助使用」）。在時間軸中，⇧↩ 會以純文字貼上選取項目。",
        "ko": "⌃⌘V는 한 번 일반 텍스트로 붙여넣은 뒤 원래 클립보드를 복원합니다(자동 붙여넣기에는 손쉬운 사용이 필요합니다). 타임라인에서는 ⇧↩로 선택 항목을 일반 텍스트로 붙여넣습니다.",
    },
    "settings.launchAtLogin": {"zh-Hant": "登入時打開", "ko": "로그인 시 실행"},
    "settings.keepHistory": {"zh-Hant": "保留歷史記錄", "ko": "기록 보관"},
    "settings.maxHistoryItems": {"zh-Hant": "歷史記錄上限", "ko": "최대 기록 항목 수"},
    "settings.clipboardPolling": {"zh-Hant": "剪貼簿輪詢", "ko": "클립보드 확인 간격"},
    "settings.seconds": {"zh-Hant": "秒", "ko": "초"},
    "settings.stackDirection": {"zh-Hant": "預設貼上方向", "ko": "기본 붙여넣기 순서"},
    "settings.stackFootnote": {
        "zh-Hant": "⇧⌘C 可打開或關閉貼上堆疊。堆疊中有內容時，在任意 App 中按 ⌘V 會貼上下一項（需要「輔助使用」）。執行時控制項位於堆疊面板與 ⋯ 選單。",
        "ko": "⇧⌘C로 붙여넣기 스택을 열고 닫을 수 있습니다. 스택에 항목이 있는 동안 다른 App에서 ⌘V를 누르면 다음 항목이 붙여넣어집니다(손쉬운 사용 필요). 실행 중 제어는 스택 패널과 ⋯ 메뉴에 있습니다.",
    },
    "settings.maxBinaryStorage": {
        "zh-Hant": "二進位資料上限：%lld MB",
        "ko": "최대 바이너리 저장 용량: %lldMB",
    },
    "settings.pruneNow": {"zh-Hant": "立即整理", "ko": "지금 정리"},
    "settings.clearKeepPinned": {
        "zh-Hant": "清除歷史記錄，保留已釘選項目",
        "ko": "기록 지우기(고정 항목 유지)",
    },
    "settings.clearAllHistory": {"zh-Hant": "清除所有歷史記錄", "ko": "모든 기록 지우기"},
    "folders.pinnedFooter": {
        "zh-Hant": "「已釘選」標籤無法重新命名或刪除。請在項目上使用「釘選／取消釘選」來管理內容。",
        "ko": "고정됨 탭은 이름을 바꾸거나 삭제할 수 없습니다. 항목의 고정/고정 해제로 내용을 관리하세요.",
    },
    "folders.noCustom": {"zh-Hant": "沒有自訂檔案夾", "ko": "사용자 폴더 없음"},
    "folders.rename": {"zh-Hant": "重新命名…", "ko": "이름 변경…"},
    "folders.addHelp": {"zh-Hant": "新增檔案夾", "ko": "폴더 추가"},
    "folders.renameHelp": {"zh-Hant": "重新命名檔案夾", "ko": "폴더 이름 변경"},
    "folders.deleteHelp": {"zh-Hant": "刪除檔案夾", "ko": "폴더 삭제"},
    "folders.footer": {
        "zh-Hant": "最多可建立 %lld 個自訂檔案夾，會顯示在「預設」與「已釘選」旁邊的標籤中。整理歷史記錄時，檔案夾中的項目會保留。",
        "ko": "사용자 폴더는 최대 %lld개까지 만들 수 있으며 기본 및 고정됨 옆 탭에 표시됩니다. 기록을 정리해도 폴더 안 항목은 유지됩니다.",
    },
    "folders.renameTitle": {"zh-Hant": "重新命名檔案夾", "ko": "폴더 이름 변경"},
    "folders.namePlaceholder": {"zh-Hant": "檔案夾名稱", "ko": "폴더 이름"},
    "folders.renameConfirm": {"zh-Hant": "重新命名", "ko": "이름 변경"},
    "privacy.analytics": {"zh-Hant": "分析", "ko": "분석"},
    "privacy.shareAnalytics": {
        "zh-Hant": "分享匿名使用分析資料",
        "ko": "익명 사용 분석 공유",
    },
    "privacy.whatWeCollect": {"zh-Hant": "我們收集的資料", "ko": "수집하는 데이터"},
    "privacy.eventsBlurb": {
        "zh-Hant": "事件資料有助於改進 Paste It（啟用、面板使用、更新等）。啟用後會以匿名方式傳送至 PostHog。",
        "ko": "이벤트는 Paste It 개선(활성화, 패널 사용, 업데이트 등)에 도움이 됩니다. 켜면 익명으로 PostHog에 전송됩니다.",
    },
    "privacy.neverCollected": {"zh-Hant": "絕不收集", "ko": "수집하지 않는 항목"},
    "privacy.productEvents": {"zh-Hant": "產品事件", "ko": "제품 이벤트"},
    "privacy.fullDisclosure": {"zh-Hant": "GitHub 上的完整說明", "ko": "GitHub에서 전체 공개 내용 보기"},
    "privacy.analyticsFooter": {
        "zh-Hant": "可選。關閉後不會傳送任何事件。詳見開放原始碼存放庫中的 %@。",
        "ko": "선택 사항입니다. 끄면 이벤트가 전송되지 않습니다. 오픈 소스 저장소의 %@를 참고하세요.",
    },
    "privacy.noIgnoredApps": {"zh-Hant": "沒有忽略的 App", "ko": "무시하는 App 없음"},
    "privacy.addApp": {"zh-Hant": "加入 App", "ko": "App 추가"},
    "privacy.removeApp": {"zh-Hant": "移除 App", "ko": "App 제거"},
    "privacy.ignoredApps": {"zh-Hant": "忽略的 App", "ko": "무시하는 App"},
    "privacy.ignoredAppsFooter": {
        "zh-Hant": "這些 App 中的複製內容不會存入歷史記錄。適用於密碼管理工具等敏感 App。",
        "ko": "이 App에서 복사한 내용은 기록에 저장되지 않습니다. 비밀번호 관리자 등 민감한 App에 사용하세요.",
    },
    "privacy.protectedContent": {"zh-Hant": "受保護內容", "ko": "보호된 콘텐츠"},
    "privacy.protectedBlurb": {
        "zh-Hant": "來自 App 的敏感剪貼簿標記（例如密碼欄位、暫時剪貼內容）會自動忽略。",
        "ko": "비밀번호 필드나 임시 클립처럼 App이 표시한 민감한 클립보드 데이터는 자동으로 무시됩니다.",
    },
    "privacy.protectedFooter": {
        "zh-Hant": "「忽略的 App」會略過整個 App 的所有內容；「受保護內容」只略過任何 App 中標記為敏感的剪貼簿資料。",
        "ko": "무시하는 App은 해당 App의 모든 복사를 건너뜁니다. 보호된 콘텐츠는 어떤 App이든 민감하다고 표시된 클립보드 데이터만 건너뜁니다.",
    },
    "privacy.addIgnoredApp": {"zh-Hant": "加入要忽略的 App", "ko": "무시할 App 추가"},
    "privacy.chooseApp": {"zh-Hant": "選擇…", "ko": "선택…"},
    "privacy.search": {"zh-Hant": "搜尋", "ko": "검색"},
    "privacy.loadingApps": {"zh-Hant": "正在載入 App…", "ko": "App 불러오는 중…"},
    "privacy.chooseAppPanel": {"zh-Hant": "選擇要忽略的 App", "ko": "무시할 App 선택"},
    "onboarding.capture.title": {"zh-Hant": "複製即可保存", "ko": "복사하여 저장"},
    "onboarding.paste.title": {"zh-Hant": "從時間軸選取", "ko": "타임라인에서 고르기"},
    "onboarding.browse.title": {"zh-Hant": "預覽與編輯", "ko": "미리보기 및 편집"},
    "onboarding.organize.title": {"zh-Hant": "多選貼上", "ko": "여러 항목 붙여넣기"},
    "onboarding.stack.title": {"zh-Hant": "貼上堆疊", "ko": "붙여넣기 스택"},
    "onboarding.capture.caption": {
        "zh-Hant": "複製任何內容 — Paste It 會保存，並在選單列閃爍 ⌘C。",
        "ko": "무엇이든 복사하세요. Paste It이 저장하고 메뉴 막대에서 ⌘C를 깜빡입니다.",
    },
    "onboarding.paste.caption": {
        "zh-Hant": "⇧⌘V 打開歷史記錄。在項目上按兩下，再按 ⌘V — 或按 ⌃⌘V 以純文字貼上。",
        "ko": "⇧⌘V로 기록을 엽니다. 항목을 두 번 클릭한 뒤 ⌘V — 또는 ⌃⌘V로 서식 없이 붙여넣습니다.",
    },
    "onboarding.browse.caption": {
        "zh-Hant": "按空白鍵可在時間軸上方預覽。點一下文字即可編輯。",
        "ko": "스페이스를 눌러 타임라인 위에서 미리봅니다. 텍스트를 클릭해 편집하세요.",
    },
    "onboarding.organize.caption": {
        "zh-Hant": "⌘-點選多個項目，再按 Return 依序貼上。",
        "ko": "⌘-클릭으로 여러 항목을 고른 뒤 Return으로 순서대로 붙여넣습니다.",
    },
    "onboarding.stack.caption": {
        "zh-Hant": "⇧⌘C 會在右側打開佇列。複製多項內容後，在目標 App 中按 ⌘V 逐一貼上。",
        "ko": "⇧⌘C로 오른쪽에 대기열을 엽니다. 여러 항목을 복사한 뒤 대상 App에서 ⌘V로 하나씩 붙여넣으세요.",
    },
    "onboarding.step.copy": {"zh-Hant": "複製", "ko": "복사"},
    "onboarding.step.saved": {"zh-Hant": "已保存", "ko": "저장됨"},
    "onboarding.step.open": {"zh-Hant": "打開", "ko": "열기"},
    "onboarding.step.doubleClick": {"zh-Hant": "按兩下", "ko": "두 번 클릭"},
    "onboarding.step.paste": {"zh-Hant": "貼上", "ko": "붙여넣기"},
    "onboarding.step.plain": {"zh-Hant": "純文字", "ko": "일반 텍스트"},
    "onboarding.step.space": {"zh-Hant": "空白鍵", "ko": "스페이스"},
    "onboarding.step.preview": {"zh-Hant": "預覽", "ko": "미리보기"},
    "onboarding.step.edit": {"zh-Hant": "編輯", "ko": "편집"},
    "onboarding.step.cmdClick": {"zh-Hant": "⌘-點選", "ko": "⌘-클릭"},
    "onboarding.step.order": {"zh-Hant": "順序", "ko": "순서"},
    "onboarding.step.return": {"zh-Hant": "Return", "ko": "Return"},
    "onboarding.demo.next": {"zh-Hant": "下一步", "ko": "다음"},
    "onboarding.demo.clickToEdit": {"zh-Hant": "點一下以編輯", "ko": "클릭하여 편집"},
    "onboarding.demo.copyToCollect": {"zh-Hant": "複製以收集", "ko": "복사하여 모으기"},
    "onboarding.demo.doubleClick": {"zh-Hant": "按兩下", "ko": "두 번 클릭"},
    "common.cancel": {"zh-Hant": "取消", "ko": "취소"},
    "common.delete": {"zh-Hant": "刪除", "ko": "삭제"},
    "common.create": {"zh-Hant": "建立", "ko": "만들기"},
}


# Product experience actions and recovery.
BATCH_CJK.update({
    "removal.undoShort": {
        "zh-Hant": "復原",
        "ko": "실행 취소"
    },
    "removal.namedFolder": {
        "zh-Hant": "從「%@」移除",
        "ko": "“%@”에서 제거"
    },
    "removal.removedFolder": {
        "zh-Hant": "已從「%@」移除",
        "ko": "“%@”에서 제거됨"
    },
    "removal.removedHistory": {
        "zh-Hant": "已從歷史記錄移除",
        "ko": "기록에서 제거됨"
    },
    "removal.unpinned": {
        "zh-Hant": "已取消釘選",
        "ko": "고정 해제됨"
    },
    "removal.restored": {
        "zh-Hant": "已復原移除",
        "ko": "제거 실행 취소됨"
    }
})

BATCH_CJK.update({
    "action.paste": {
        "zh-Hant": "直接貼上",
        "ko": "바로 붙여넣기"
    },
    "action.copyOnly": {
        "zh-Hant": "僅複製",
        "ko": "복사만"
    },
    "action.cannotEdit": {
        "zh-Hant": "此剪貼項不支援編輯",
        "ko": "이 항목은 편집할 수 없습니다"
    },
    "removal.everywhere": {
        "zh-Hant": "從所有位置刪除",
        "ko": "모든 위치에서 삭제"
    },
    "removal.everywhereDetail": {
        "zh-Hant": "從歷史、釘選和所有檔案夾中刪除此項？此操作無法還原。",
        "ko": "기록, 고정 및 모든 폴더에서 이 항목을 삭제할까요? 실행 취소할 수 없습니다."
    },
    "action.dismiss": {
        "zh-Hant": "關閉提示",
        "ko": "메시지 닫기"
    },
    "action.retry": {
        "zh-Hant": "重試",
        "ko": "다시 시도"
    },
    "action.returnToApp": {
        "zh-Hant": "返回目標應用程式",
        "ko": "앱으로 돌아가기"
    },
    "action.selectionCount": {
        "zh-Hant": "已選 %lld 項",
        "ko": "%lld개 선택됨"
    },
    "removal.undo": {
        "zh-Hant": "還原移除",
        "ko": "제거 실행 취소"
    },
    "removal.undoHelp": {
        "zh-Hant": "30 秒內可還原最近的移除（⌘Z）。",
        "ko": "30초 이내의 제거를 실행 취소합니다 (⌘Z)."
    },
    "action.enablePaste": {
        "zh-Hant": "啟用直接貼上",
        "ko": "바로 붙여넣기 활성화"
    },
    "removal.stillSaved": {
        "zh-Hant": "已從歷史移除，仍儲存在釘選或檔案夾中",
        "ko": "기록에서 제거했으며 고정 또는 폴더에는 남아 있습니다"
    },
    "removal.history": {
        "zh-Hant": "從歷史移除",
        "ko": "기록에서 제거"
    },
    "action.copySingle": {
        "zh-Hant": "請選擇一項進行複製。多項可用 ⇧Return 以純文字貼上。",
        "ko": "복사할 항목 하나를 선택하세요. 여러 항목은 ⇧Return으로 일반 텍스트로 붙여넣을 수 있습니다."
    },
    "action.writeFailed": {
        "zh-Hant": "無法複製此項，內容或附件可能無法使用。請復原檔案後重試。",
        "ko": "내용이나 첨부 파일을 사용할 수 없어 복사하지 못했습니다. 파일을 복원한 후 다시 시도하세요."
    },
    "action.copiedManual": {
        "zh-Hant": "已複製。返回目標應用程式後按 ⌘V。開啟輔助使用即可直接貼上。",
        "ko": "복사했습니다. 대상 앱으로 돌아가 ⌘V를 누르세요. 바로 붙여넣으려면 손쉬운 사용을 허용하세요."
    },
    "action.copied": {
        "zh-Hant": "已複製到剪貼簿",
        "ko": "클립보드에 복사했습니다"
    },
    "action.multiPermission": {
        "zh-Hant": "請啟用輔助使用以貼上多項，或選擇一項複製後手動貼上。",
        "ko": "여러 항목을 붙여넣으려면 손쉬운 사용을 허용하거나 항목 하나를 선택해 수동으로 복사하고 붙여넣으세요."
    },
    "action.focusChanged": {
        "zh-Hant": "目標應用程式或權限已變更，貼上已停止。請聚焦目標位置後重試剩餘項目。",
        "ko": "대상 앱이나 권한이 변경되어 중단했습니다. 대상에 포커스를 맞춘 후 나머지 항목을 다시 시도하세요."
    },
    "action.pasteSent": {
        "zh-Hant": "已傳送貼上要求",
        "ko": "붙여넣기 요청을 보냈습니다"
    },
    "removal.confirmTitle": {
        "zh-Hant": "確認歷史清理範圍",
        "ko": "기록 정리 범위 확인"
    },
    "removal.confirmCount": {
        "zh-Hant": "將永久刪除 %lld 項。此操作無法還原，並會結束先前的移除還原。",
        "ko": "%lld개 항목을 영구 삭제합니다. 이 작업은 실행 취소할 수 없으며 이전 제거의 실행 취소도 종료됩니다."
    },
    "removal.keepSaved": {
        "zh-Hant": "釘選和檔案夾中的內容將保留。",
        "ko": "고정 및 폴더의 항목은 유지됩니다."
    },
    "removal.includeSaved": {
        "zh-Hant": "包括釘選和所有檔案夾中的內容，檔案夾本身將保留。",
        "ko": "고정 및 모든 폴더의 항목이 포함됩니다. 폴더 자체는 유지됩니다."
    },
    "removal.newRetention": {
        "zh-Hant": "新的保留期限：%@",
        "ko": "새 보관 기간: %@"
    },
    "removal.confirmDelete": {
        "zh-Hant": "刪除已確認的記錄",
        "ko": "확인한 항목 삭제"
    },
    "removal.failedTitle": {
        "zh-Hant": "歷史記錄未變更",
        "ko": "기록이 변경되지 않았습니다"
    },
    "action.setting": {
        "zh-Hant": "時間軸主要操作",
        "ko": "타임라인 기본 동작"
    },
    "action.settingDetail": {
        "zh-Hant": "按兩下、Return 和 ⌘1–9 統一執行所選操作，預設直接貼上。⇧Return 一律以純文字貼上。",
        "ko": "더블 클릭, Return, ⌘1–9는 선택한 동작을 실행합니다. 기본값은 바로 붙여넣기입니다. ⇧Return은 항상 일반 텍스트로 붙여넣습니다."
    },
    "removal.clearKeepSaved": {
        "zh-Hant": "清除歷史，保留釘選和檔案夾…",
        "ko": "기록 지우기, 고정 및 폴더 유지…"
    },
    "action.permissionReady": {
        "zh-Hant": "已啟用直接貼上",
        "ko": "바로 붙여넣기가 활성화되었습니다"
    },
    "action.permissionNeeded": {
        "zh-Hant": "直接貼上需要輔助使用權限",
        "ko": "바로 붙여넣기에 손쉬운 사용 권한이 필요합니다"
    },
    "action.permissionDetail": {
        "zh-Hant": "輔助使用允許 Paste It 向目標應用程式傳送 ⌘V。未授權也可以複製內容後手動貼上。",
        "ko": "손쉬운 사용을 허용하면 Paste It이 대상 앱에 ⌘V를 보낼 수 있습니다. 허용하지 않아도 복사 후 수동으로 붙여넣을 수 있습니다."
    },
    "removal.saveFailed": {
        "zh-Hant": "無法儲存變更，已復原歷史記錄，請重試。",
        "ko": "변경 사항을 저장하지 못해 기록을 복원했습니다. 다시 시도하세요."
    },
    "action.tutorial": {
        "zh-Hant": "選取一項，按 ⌘C 複製，再到目標應用程式按 ⌘V。可在設定中選擇直接貼上以一步完成。",
        "ko": "항목을 선택하고 ⌘C로 복사한 후 대상 앱에서 ⌘V를 누르세요. 설정에서 바로 붙여넣기를 선택하면 한 번에 재사용할 수 있습니다."
    }
})


# Native settings navigation and grouped forms.
BATCH_CJK.update({
    "settings.windowTitle": {
        "zh-Hant": "Paste It 設定",
        "ko": "Paste It 설정"
    },
    "settings.sidebar.clipboard": {"zh-Hant": "剪貼簿", "ko": "클립보드"},
    "settings.tab.clipboard": {
        "zh-Hant": "剪貼簿與記錄",
        "ko": "클립보드 및 기록"
    },
    "settings.group.startup": {
        "zh-Hant": "啟動",
        "ko": "시작"
    },
    "settings.group.pasting": {
        "zh-Hant": "貼上行為",
        "ko": "붙여넣기"
    },
    "settings.group.shortcuts": {
        "zh-Hant": "鍵盤快速鍵",
        "ko": "키보드 단축키"
    },
    "settings.group.capture": {
        "zh-Hant": "剪貼簿擷取",
        "ko": "캡처"
    },
    "settings.group.history": {
        "zh-Hant": "歷史記錄",
        "ko": "기록"
    },
    "settings.group.advanced": {
        "zh-Hant": "進階設定",
        "ko": "고급 설정"
    },
    "settings.group.permissions": {
        "zh-Hant": "系統權限",
        "ko": "시스템 권한"
    },
    "settings.group.cleanup": {
        "zh-Hant": "清理記錄",
        "ko": "기록 정리"
    },
    "settings.group.updates": {
        "zh-Hant": "應用程式更新",
        "ko": "업데이트"
    },
    "settings.automaticallyCheckUpdates": {
        "zh-Hant": "自動檢查更新",
        "ko": "업데이트 자동 확인"
    },
    "settings.automaticallyDownloadUpdates": {
        "zh-Hant": "自動下載更新",
        "ko": "업데이트 자동 다운로드"
    },
    "settings.automaticUpdatesHelp": {
        "zh-Hant": "更新會在背景下載，準備就緒後提示重新啟動 Paste It。你也可以選擇結束應用程式時安裝。",
        "ko": "업데이트는 백그라운드에서 다운로드됩니다. 업데이트가 준비되면 Paste It을 다시 시작하라는 알림이 표시됩니다. 앱을 종료할 때 설치하도록 선택할 수도 있습니다."
    },
    "settings.group.help": {
        "zh-Hant": "輔助說明",
        "ko": "도움말"
    },
    "settings.featureGuide": {
        "zh-Hant": "功能指南…",
        "ko": "기능 가이드…"
    },
    "onboarding.skip": {
        "zh-Hant": "略過",
        "ko": "건너뛰기"
    },
    "onboarding.back": {
        "zh-Hant": "返回",
        "ko": "뒤로"
    },
    "onboarding.interactive.sampleClip": {
        "zh-Hant": "Paste It 會將你複製的內容保存在本機，隨時隨地取用。",
        "ko": "Paste It은 복사한 내용을 로컬에 저장해 필요할 때 바로 꺼내 쓸 수 있습니다."
    },
    "onboarding.v2.copy.title": {
        "zh-Hant": "複製這段範例內容來儲存",
        "ko": "이 예시 문구를 복사해 저장해 보세요"
    },
    "onboarding.v2.copy.subtitle": {
        "zh-Hant": "現在按下 ⌘C —— 看鍵帽亮起，選單列中的 ⌘C 也會同步閃爍。",
        "ko": "지금 ⌘C를 눌러 보세요. 키캡이 켜지고 메뉴 막대의 ⌘C도 함께 깜박입니다."
    },
    "onboarding.v2.copy.badge": {
        "zh-Hant": "範例片段",
        "ko": "예시 클립"
    },
    "onboarding.v2.copy.captured": {
        "zh-Hant": "已儲存！",
        "ko": "저장됨!"
    },
    "onboarding.v2.copy.button": {
        "zh-Hant": "複製範例",
        "ko": "예시 복사"
    },
    "onboarding.v2.or": {
        "zh-Hant": "或",
        "ko": "또는"
    },
    "onboarding.v2.step.copy": {
        "zh-Hant": "複製內容",
        "ko": "복사하기"
    },
    "onboarding.v2.step.open": {
        "zh-Hant": "叫出面板",
        "ko": "패널 열기"
    },
    "onboarding.v2.step.paste": {
        "zh-Hant": "一鍵貼上",
        "ko": "붙여넣기"
    },
    "onboarding.v2.input.label": {
        "zh-Hant": "練習輸入框",
        "ko": "연습용 입력창"
    },
    "onboarding.v2.focus.title": {
        "zh-Hant": "先點擊下方輸入框放好游標",
        "ko": "먼저 아래 입력창을 클릭해 커서를 놓으세요"
    },
    "onboarding.v2.focus.subtitle": {
        "zh-Hant": "就像平時在備忘錄或聊天室貼上一樣：先點一下文字要貼進去的位置。",
        "ko": "메모나 메신저에 붙여넣을 때처럼 먼저 텍스트가 들어갈 위치를 클릭합니다."
    },
    "onboarding.v2.focus.clickTag": {
        "zh-Hant": "第 1 步：點此放游標",
        "ko": "1단계: 여기를 클릭"
    },
    "onboarding.v2.focus.cursorReadyTag": {
        "zh-Hant": "游標閃爍中",
        "ko": "커서 깜박임"
    },
    "onboarding.v2.focus.placeholderTap": {
        "zh-Hant": "點這裡放好輸入游標…",
        "ko": "여기를 클릭해 커서를 놓으세요…"
    },
    "onboarding.v2.focus.placeholderReady": {
        "zh-Hant": "待會貼上的內容會直接出現在這裡…",
        "ko": "붙여넣은 내용이 바로 여기에 표시됩니다…"
    },
    "onboarding.v2.focus.inlineBeforeFocus": {
        "zh-Hant": "點擊上方輸入框放好游標後，按 ⇧⌘V 打開剪貼簿：",
        "ko": "위 입력창을 클릭해 커서를 놓은 뒤 ⇧⌘V를 누르세요:"
    },
    "onboarding.v2.open.title": {
        "zh-Hant": "現在按 ⇧⌘V 叫出剪貼簿面板",
        "ko": "이제 ⇧⌘V를 눌러 클립보드 패널을 여세요"
    },
    "onboarding.v2.open.subtitle": {
        "zh-Hant": "游標已在輸入框內閃爍。按住 ⇧ 與 ⌘ 再按 V，叫出底部面板。",
        "ko": "입력창에서 커서가 깜박이고 있습니다. ⇧와 ⌘를 누른 채 V를 누르세요."
    },
    "onboarding.v2.open.inlinePrompt": {
        "zh-Hant": "現在按住 ⇧ + ⌘，再按 V 打開剪貼簿面板：",
        "ko": "지금 ⇧ + ⌘를 누른 상태에서 V를 눌러 패널을 여세요:"
    },
    "onboarding.v2.open.conflict": {
        "zh-Hant": "⇧⌘V 可能正被其他 App 佔用。",
        "ko": "⇧⌘V를 다른 앱이 사용 중일 수 있습니다."
    },
    "onboarding.v2.open.fallback": {
        "zh-Hant": "開啟時間軸",
        "ko": "타임라인 열기"
    },
    "onboarding.v2.pick.title": {
        "zh-Hant": "把下方卡片貼進上面的輸入框",
        "ko": "아래 카드를 위 입력창에 붙여넣으세요"
    },
    "onboarding.v2.pick.subtitle": {
        "zh-Hant": "在下方彈出的面板中按 Return 或點兩下卡片，內容就會直接貼入上方輸入框。",
        "ko": "아래 패널에서 Return을 누르거나 카드를 이중 클릭하면 위 입력창에 바로 들어갑니다."
    },
    "onboarding.v2.pick.targetTag": {
        "zh-Hant": "等待貼入…",
        "ko": "붙여넣기 대기 중…"
    },
    "onboarding.v2.pick.inlinePrompt": {
        "zh-Hant": "在下方彈出的面板中，按 Return 或點兩下剛才的卡片：",
        "ko": "아래 패널에서 Return을 누르거나 방금 복사한 카드를 이중 클릭하세요:"
    },
    "onboarding.v2.pick.alt": {
        "zh-Hant": "按 Return、按 ⌘1 或點兩下下方卡片",
        "ko": "Return, ⌘1을 누르거나 아래 카드를 이중 클릭하세요"
    },
    "onboarding.v2.ax.title": {
        "zh-Hant": "開啟一步直貼權限",
        "ko": "원스텝 붙여넣기 활성화"
    },
    "onboarding.v2.ax.subtitle": {
        "zh-Hant": "授權輔助使用一次，即可在所有 Mac App 中選卡後直接貼入。",
        "ko": "손쉬운 사용을 한 번만 허용하면 모든 Mac 앱에 바로 붙여넣을 수 있습니다."
    },
    "onboarding.v2.ax.step1": {
        "zh-Hant": "1. 點擊下方「授權輔助使用…」（若系統跳出提示，請選「打開系統設定」）。",
        "ko": "1. 아래 ‘손쉬운 사용 허용…’을 클릭하세요(시스템 알림이 뜨면 시스템 설정 열기 선택)."
    },
    "onboarding.v2.ax.step2": {
        "zh-Hant": "2. 在「隱私權與安全性 → 輔助使用」中開啟 Paste It，隨後會自動返回並完成貼上。",
        "ko": "2. ‘개인정보 보호 및 보안 → 손쉬운 사용’에서 Paste It을 켜면 자동으로 돌아와 붙여넣습니다."
    },
    "onboarding.v2.ax.waiting": {
        "zh-Hant": "等待授權中 —— 同時解鎖 ⌃⌘V 純文字貼上與貼上堆疊",
        "ko": "권한 대기 중 — ⌃⌘V 서식 없이 붙여넣기와 붙여넣기 스택도 함께 열립니다"
    },
    "onboarding.v2.ax.grantButton": {
        "zh-Hant": "授權輔助使用…",
        "ko": "손쉬운 사용 허용…"
    },
    "onboarding.v2.ax.skipButton": {
        "zh-Hant": "暫不授權，改用僅複製模式",
        "ko": "권한 없이 복사 전용으로 계속"
    },
    "onboarding.v2.manual.title": {
        "zh-Hant": "貼到輸入框中",
        "ko": "입력 상자에 붙여넣기"
    },
    "onboarding.v2.manual.subtitle": {
        "zh-Hant": "已複製到剪貼簿！在下方輸入框按 ⌘V 即可完成。",
        "ko": "복사되었습니다! 아래 입력 상자에서 ⌘V를 눌러 완료하세요."
    },
    "onboarding.v2.manual.placeholder": {
        "zh-Hant": "點這裡並按 ⌘V 貼上…",
        "ko": "여기를 클릭하고 ⌘V를 눌러 붙여넣기…"
    },
    "onboarding.v2.manual.targetTag": {
        "zh-Hant": "在此按 ⌘V",
        "ko": "여기서 ⌘V"
    },
    "onboarding.v2.done.pastedTag": {
        "zh-Hant": "已貼入！",
        "ko": "붙여넣기 완료!"
    },
    "onboarding.v2.done.title": {
        "zh-Hant": "全部就緒！",
        "ko": "모두 준비되었습니다!"
    },
    "onboarding.v2.done.subtitle": {
        "zh-Hant": "已掌握複製、⇧⌘V 叫出與貼上全流程。Paste It 會在選單列安靜待命。",
        "ko": "복사, ⇧⌘V 열기, 붙여넣기까지 완료했습니다. Paste It은 메뉴 막대에서 조용히 대기합니다."
    },
    "onboarding.v2.done.modeDirect": {
        "zh-Hant": "已啟用直接貼上 —— 選卡即可一步貼入目標 App",
        "ko": "직접 붙여넣기 활성화됨 — 원스텝 붙여넣기 준비 완료"
    },
    "onboarding.v2.done.modeCopyOnly": {
        "zh-Hant": "目前為僅複製模式 —— 隨時可在設定中開啟直接貼上",
        "ko": "복사 전용 모드 — 설정에서 언제든 직접 붙여넣기를 켤 수 있습니다"
    },
    "onboarding.v2.done.startButton": {
        "zh-Hant": "開始使用 Paste It",
        "ko": "Paste It 시작하기"
    }
})


def merge_batch_cjk(strings: dict[str, dict[str, str]]) -> dict[str, dict[str, str]]:
    merged = {key: dict(locs) for key, locs in strings.items()}
    missing = set(merged) - set(BATCH_CJK)
    if missing:
        raise SystemExit(f"Missing batch-CJK translations for: {sorted(missing)}")
    extra = set(BATCH_CJK) - set(merged)
    if extra:
        raise SystemExit(f"Unknown batch-CJK keys: {sorted(extra)}")
    for key, locs in BATCH_CJK.items():
        merged[key].update(locs)
    return merged
