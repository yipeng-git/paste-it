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
    "timeline.typeToSearch": {"zh-Hant": "直接輸入以搜尋…", "ko": "입력하여 검색…"},
    "timeline.searchHistory": {"zh-Hant": "搜尋歷史記錄", "ko": "기록 검색"},
    "timeline.searchAllHistory": {"zh-Hant": "在全部歷史記錄中搜尋", "ko": "전체 기록에서 검색"},
    "timeline.clearFilters": {"zh-Hant": "清除篩選條件", "ko": "필터 모두 지우기"},
    "timeline.clearSearch": {"zh-Hant": "清除搜尋", "ko": "검색어 지우기"},
    "timeline.noMatch": {"zh-Hant": "沒有符合的項目", "ko": "일치하는 항목 없음"},
    "timeline.noMatchesInScope": {"zh-Hant": "在「%@」中找不到符合的項目", "ko": "'%@'에서 일치하는 항목이 없습니다"},
    "filter.date.header": {"zh-Hant": "依日期篩選", "ko": "날짜별 필터"},
    "filter.date.all": {"zh-Hant": "不限時間", "ko": "전체 기간"},
    "filter.date.today": {"zh-Hant": "今天", "ko": "오늘"},
    "filter.date.week": {"zh-Hant": "過去 7 天", "ko": "최근 7일"},
    "filter.date.month": {"zh-Hant": "過去 30 天", "ko": "최근 30일"},
    "filter.source.header": {"zh-Hant": "依應用程式篩選", "ko": "앱별 필터"},
    "filter.source.all": {"zh-Hant": "所有應用程式", "ko": "모든 앱"},
    "filter.clearAll": {"zh-Hant": "清除所有篩選", "ko": "모든 필터 지우기"},
    "filter.clearDate": {"zh-Hant": "清除日期篩選", "ko": "날짜 필터 지우기"},
    "filter.clearSource": {"zh-Hant": "清除應用程式篩選", "ko": "앱 필터 지우기"},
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
    },
    "settings.tab.historyStorage": {
        "zh-Hant": "歷史與儲存空間",
        "ko": "기록 및 저장 공간"
    },
    "settings.tab.stackFolders": {
        "zh-Hant": "堆疊與檔案夾",
        "ko": "스택 및 폴더"
    },
    "settings.tab.privacyIntegrations": {
        "zh-Hant": "隱私權與整合",
        "ko": "개인정보 및 연동"
    },
    "settings.sidebar.historyStorage": {
        "zh-Hant": "歷史與儲存",
        "ko": "기록 및 저장 공간"
    },
    "settings.sidebar.stackFolders": {
        "zh-Hant": "堆疊與檔案夾",
        "ko": "스택 및 폴더"
    },
    "settings.sidebar.privacyIntegrations": {
        "zh-Hant": "隱私權與整合",
        "ko": "개인정보 및 연동"
    },
    "settings.defaultBadge": {
        "zh-Hant": "預設",
        "ko": "기본"
    },
    "settings.pasteCardSubtitle": {
        "zh-Hant": "點兩下、按 Return 或 ⌘1–9 直接貼入目前作用中的 App。",
        "ko": "이중 클릭, Return 또는 ⌘1–9로 현재 활성 앱에 바로 붙여넣습니다."
    },
    "settings.copyCardSubtitle": {
        "zh-Hant": "無須輔助使用權限，僅寫入剪貼簿後由你手動按 ⌘V。",
        "ko": "손쉬운 사용 권한 없이 클립보드에 복사하며 직접 ⌘V를 누릅니다."
    },
    "settings.permissionReadyDetail": {
        "zh-Hant": "已授權輔助使用，支援一步直貼、⌃⌘V 純文字貼上與貼上堆疊。",
        "ko": "손쉬운 사용이 허용되어 바로 붙여넣기, ⌃⌘V, 붙여넣기 스택을 사용할 수 있습니다."
    },
    "settings.statusReady": {
        "zh-Hant": "已就緒",
        "ko": "준비됨"
    },
    "settings.shortcutPauseCapture": {
        "zh-Hant": "暫停 / 恢復擷取（選單內）",
        "ko": "캡처 일시 정지 / 재개(메뉴)"
    },
    "settings.storageQuotaSummary": {
        "zh-Hant": "/ %@ 附件上限 · 共 %lld 項",
        "ko": "/ 첨부 한도 %@ · %lld개"
    },
    "settings.storageAttachments": {
        "zh-Hant": "原圖與檔案",
        "ko": "첨부 파일"
    },
    "settings.storageThumbnails": {
        "zh-Hant": "縮圖",
        "ko": "썸네일"
    },
    "settings.storageDatabase": {
        "zh-Hant": "文字與索引",
        "ko": "텍스트 및 색인"
    },
    "settings.storageLimitLabel": {
        "zh-Hant": "附件儲存空間上限",
        "ko": "첨부 파일 저장 한도"
    },
    "settings.cleanupUnsavedLabel": {
        "zh-Hant": "未收藏的一般歷史項目",
        "ko": "저장되지 않은 일반 기록"
    },
    "settings.cleanupEverythingLabel": {
        "zh-Hant": "包含已釘選與檔案夾在內的全部記錄",
        "ko": "고정됨 및 폴더를 포함한 모든 기록"
    },
    "settings.stackFifoCardSubtitle": {
        "zh-Hant": "依複製的先後順序逐一貼上，最適合連續填寫表單。",
        "ko": "복사한 순서대로 차례로 붙여넣어 여러 입력란 작성에 적합합니다."
    },
    "settings.stackLifoCardSubtitle": {
        "zh-Hant": "優先貼上最新複製的項目，從堆疊頂端往後依序回退。",
        "ko": "가장 최근에 복사한 항목부터 역순으로 붙여넣습니다."
    },
    "folders.previewLabel": {
        "zh-Hant": "時間軸標籤列預覽",
        "ko": "타임라인 탭 미리보기"
    },
    "folders.pinnedSubtitle": {
        "zh-Hant": "系統內建標籤 · 可在任意項目上釘選或取消釘選",
        "ko": "기본 탭 · 모든 클립에서 고정 또는 고정 해제"
    },
    "folders.quotaCount": {
        "zh-Hant": "已使用 %lld / %lld 個自訂檔案夾",
        "ko": "사용자 지정 폴더 %lld / %lld개 사용 중"
    },
    "privacy.protectedInlineBadge": {
        "zh-Hant": "密碼欄位與暫存剪貼簿標記已預設全域自動略過",
        "ko": "비밀번호 및 임시 클립보드 마커는 자동으로 건너뜁니다"
    },
    "privacy.mcpSection": {
        "zh-Hant": "本機 MCP 伺服器",
        "ko": "로컬 MCP 서버"
    },
    "privacy.mcpEnable": {
        "zh-Hant": "啟用本機 MCP 伺服器",
        "ko": "로컬 MCP 서버 활성화"
    },
    "privacy.mcpReadOnlyBadge": {
        "zh-Hant": "僅限本機 · 唯讀",
        "ko": "로컬 전용 · 읽기 전용"
    },
    "privacy.mcpCopied": {
        "zh-Hant": "已複製",
        "ko": "복사됨"
    },
    "privacy.mcpFooter": {
        "zh-Hant": "允許本機 AI Agent 在 Paste It 執行期間透過 127.0.0.1 搜尋與讀取剪貼簿歷史。絕不開放修改時間軸、擷取或設定。",
        "ko": "Paste It 실행 중 로컬 AI 에이전트가 127.0.0.1을 통해 기록을 검색하고 읽을 수 있도록 합니다. 기록이나 설정 변경 권한은 노출되지 않습니다."
    },
    "settings.unlimitedByStorage": {
        "zh-Hant": "不限筆數（依儲存空間控制）",
        "ko": "무제한(저장 공간 한도 기준)"
    },
    "settings.newMaxItemsNotice": {
        "zh-Hant": "新的筆數上限：%@",
        "ko": "새 항목 수 한도: %@"
    },
    "settings.sidebarCapturing": {
        "zh-Hant": "監聽中",
        "ko": "캡처 중"
    },
    "settings.sidebarPaused": {
        "zh-Hant": "已暫停擷取",
        "ko": "일시 정지됨"
    },
    "settings.sidebarClipCount": {
        "zh-Hant": "本機已存 %lld 項",
        "ko": "이 Mac에 %lld개 저장됨"
    },
    "settings.guidePracticeBadge": {
        "zh-Hant": "動手實作",
        "ko": "직접 실습"
    },
    "settings.guidePracticeTitle": {
        "zh-Hant": "新手實作練習",
        "ko": "기본 조작 실습"
    },
    "settings.guidePracticeSubtitle": {
        "zh-Hant": "在互動輸入框中親手練習複製、⇧⌘V 叫出面板與一鍵貼上。",
        "ko": "실습용 입력창에서 복사, ⇧⌘V 열기, 바로 붙여넣기를 직접 연습합니다."
    },
    "settings.guideTourTitle": {
        "zh-Hant": "進階技巧實驗室",
        "ko": "고급 기능 실습실"
    },
    "settings.guideLabBadge": {
        "zh-Hant": "4 關實作",
        "ko": "4단계 실습"
    },
    "settings.guideLabSubtitle": {
        "zh-Hant": "親手實作空白鍵預覽、就地編輯、⌘ 多選連貼與貼上堆疊。",
        "ko": "Space 미리보기, 인라인 편집, 다중 선택, 붙여넣기 스택을 직접 실습합니다."
    },
    "common.close": {
        "zh-Hant": "關閉",
        "ko": "닫기"
    },
    "lab.windowTitle": {
        "zh-Hant": "進階技巧互動實驗室",
        "ko": "고급 기능 인터랙티브 실습실"
    },
    "lab.reset": {
        "zh-Hant": "重置進度",
        "ko": "초기화"
    },
    "lab.allMasteredBadge": {
        "zh-Hant": "已全部掌握 4 / 4 ✓",
        "ko": "4 / 4 모두 마스터 ✓"
    },
    "lab.masteredCountBadge": {
        "zh-Hant": "已掌握 %lld / 4",
        "ko": "%lld / 4 완료"
    },
    "lab.tab.previewEdit": {
        "zh-Hant": "預覽與編輯",
        "ko": "미리보기·편집"
    },
    "lab.tab.plainPaste": {
        "zh-Hant": "純文字淨化",
        "ko": "순수 텍스트"
    },
    "lab.tab.multiSelect": {
        "zh-Hant": "⌘ 多選連貼",
        "ko": "다중 선택"
    },
    "lab.tab.pasteStack": {
        "zh-Hant": "連續貼上堆疊",
        "ko": "붙여넣기 스택"
    },
    "lab.completedTag": {
        "zh-Hant": "已過關 ✓",
        "ko": "완료됨 ✓"
    },
    "lab.nextSkill": {
        "zh-Hant": "下一關 →",
        "ko": "다음 스킬 →"
    },
    "lab.doneButton": {
        "zh-Hant": "完成",
        "ko": "완료"
    },
    "lab.orWord": {
        "zh-Hant": "或",
        "ko": "또는"
    },
    "lab.m0.title": {
        "zh-Hant": "空白鍵大氣泡預覽 & 貼上前原地改字",
        "ko": "Space 미리보기 및 붙여넣기 전 즉시 편집"
    },
    "lab.m0.subtitle": {
        "zh-Hant": "按 Space 叫出預覽氣泡，再按 ⌘E（或直接點擊文字）即可原地微調內容並儲存。",
        "ko": "Space를 눌러 큰 미리보기를 열고 ⌘E(또는 텍스트 클릭)로 내용을 바로 수정해 보세요."
    },
    "lab.m0.step1Hint": {
        "zh-Hant": "第 1 步：按 Space 叫出預覽",
        "ko": "1단계: Space로 미리보기"
    },
    "lab.m0.step2Hint": {
        "zh-Hant": "第 2 步：按 ⌘E 或點文字修改",
        "ko": "2단계: ⌘E 또는 텍스트 클릭"
    },
    "lab.m0.sampleText": {
        "zh-Hant": "週四 15:00 產品設計評審 — 3號會議室",
        "ko": "제품 디자인 리뷰 — 목요일 15:00 · 회의실 B"
    },
    "lab.m0.quickEditedText": {
        "zh-Hant": "週五 16:30 產品設計評審 — 線上會議",
        "ko": "제품 디자인 리뷰 — 금요일 16:30 · 온라인"
    },
    "lab.m0.bubbleHeader": {
        "zh-Hant": "Space 預覽氣泡",
        "ko": "Space 미리보기"
    },
    "lab.m0.saveEdit": {
        "zh-Hant": "儲存修改 ↩",
        "ko": "저장 ↩"
    },
    "lab.m0.editButton": {
        "zh-Hant": "編輯 (⌘E)",
        "ko": "편집(⌘E)"
    },
    "lab.m0.quickTry": {
        "zh-Hant": "一鍵填入範例：",
        "ko": "빠른 변경:"
    },
    "lab.m0.pressSpacePrompt": {
        "zh-Hant": "按下鍵盤上的空白鍵 Space（或點擊下方 Space 鍵帽）",
        "ko": "키보드의 스페이스바를 누르세요(또는 아래 Space 클릭)"
    },
    "lab.m0.updatedTag": {
        "zh-Hant": "已原地更新",
        "ko": "수정됨"
    },
    "lab.m1.title": {
        "zh-Hant": "⌃⌘V 單次純文字無格式淨化貼上",
        "ko": "⌃⌘V 일회성 서식 제거 붙여넣기"
    },
    "lab.m1.subtitle": {
        "zh-Hant": "按 ⌃⌘V（或時間軸內按 ⇧↩）剝離大字級與花俏底色，同時完整保留原剪貼簿裡的富文字。",
        "ko": "⌃⌘V(타임라인에서는 ⇧↩)를 눌러 원본 서식은 클립보드에 유지한 채 깔끔한 텍스트만 붙여넣습니다."
    },
    "lab.m1.stepHint": {
        "zh-Hant": "試試方式 1 或方式 2",
        "ko": "방법 1 또는 2 시도"
    },
    "lab.m1.richSourceTitle": {
        "zh-Hant": "目前剪貼簿（帶樣式富文字）",
        "ko": "현재 클립보드(서식 있는 HTML)"
    },
    "lab.m1.richPreserved": {
        "zh-Hant": "原剪貼簿中的富文字依然完整保留！",
        "ko": "클립보드의 원본 서식 텍스트는 그대로 유지됩니다!"
    },
    "lab.m1.richWarning": {
        "zh-Hant": "直接按 ⌘V 會把刺眼的大字級與底色一起貼過去。",
        "ko": "일반 ⌘V를 누르면 크고 화려한 보라색 서식까지 그대로 붙여넣어집니다."
    },
    "lab.m1.targetDocTitle": {
        "zh-Hant": "目標郵件草稿框",
        "ko": "이메일 답장 초안"
    },
    "lab.m1.cleanedBadge": {
        "zh-Hant": "純文字已貼入 ✓",
        "ko": "순수 텍스트 ✓"
    },
    "lab.m1.emailGreeting": {
        "zh-Hant": "Hi 團隊，同步一下最新進展：",
        "ko": "안녕하세요 팀, 주요 현황 공유드립니다:"
    },
    "lab.m1.waitingPlaceholder": {
        "zh-Hant": "按下 ⌃⌘V（或點擊下方按鈕）將純淨文字貼入此處…",
        "ko": "⌃⌘V를 누르거나 아래 버튼을 클릭해 깔끔한 텍스트를 붙여넣으세요…"
    },
    "lab.m1.tryButton": {
        "zh-Hant": "無格式淨化貼上 (⌃⌘V)",
        "ko": "서식 없이 붙여넣기(⌃⌘V)"
    },
    "lab.m2.title": {
        "zh-Hant": "⌘-點擊多選與依序批次連貼",
        "ko": "⌘-클릭 다중 선택 및 순서대로 붙여넣기"
    },
    "lab.m2.subtitle": {
        "zh-Hant": "依任意順序點選多張卡片產生 ① ② ③ 序號徽章，再按 Return 一次性依序輸出。",
        "ko": "원하는 순서대로 여러 카드를 클릭해 ① ② ③ 번호를 매긴 뒤 Return으로 한 번에 붙여넣습니다."
    },
    "lab.m2.step1Hint": {
        "zh-Hant": "第 1 步：點選下方 2–3 張卡片",
        "ko": "1단계: 아래 카드 2~3개 클릭"
    },
    "lab.m2.step2Hint": {
        "zh-Hant": "第 2 步：按 Return 依序連貼",
        "ko": "2단계: Return으로 순서대로 붙여넣기"
    },
    "lab.m2.card1Label": {
        "zh-Hant": "聯絡人",
        "ko": "담당자"
    },
    "lab.m2.card2Label": {
        "zh-Hant": "信箱",
        "ko": "이메일"
    },
    "lab.m2.card3Label": {
        "zh-Hant": "工單號",
        "ko": "주문 번호"
    },
    "lab.m2.targetTitle": {
        "zh-Hant": "目標記錄框",
        "ko": "대상 메모창"
    },
    "lab.m2.pasteSelectedButton": {
        "zh-Hant": "依順序貼上已選 %lld 項 ↩",
        "ko": "선택한 %lld개 순서대로 붙여넣기 ↩"
    },
    "lab.m2.emptyTargetHint": {
        "zh-Hant": "在下方點選 2–3 張卡片（試試倒序點選！），然後按 Return…",
        "ko": "아래 카드 2~3개를 클릭한 뒤(역순으로도 클릭해 보세요!) Return을 누르세요…"
    },
    "lab.m2.plusClick": {
        "zh-Hant": "+ 點選多張卡片",
        "ko": "+ 카드 클릭"
    },
    "lab.m3.title": {
        "zh-Hant": "⇧⌘C Paste Stack 跨應用連續填表佇列",
        "ko": "⇧⌘C 붙여넣기 스택으로 연속 폼 입력"
    },
    "lab.m3.subtitle": {
        "zh-Hant": "按 ⇧⌘C 開啟佇列，連續複製多項入列；切到表格後只需連按 ⌘V 即可逐項取出填入。",
        "ko": "⇧⌘C로 스택을 열고 여러 항목을 복사한 뒤 ⌘V만 반복해서 누르면 순서대로 입력됩니다."
    },
    "lab.m3.step1Hint": {
        "zh-Hant": "第 1 步：按 ⇧⌘C 開啟收集佇列",
        "ko": "1단계: ⇧⌘C로 스택 열기"
    },
    "lab.m3.step2Hint": {
        "zh-Hant": "第 2 步：按 ⌘C 或點擊素材入列",
        "ko": "2단계: ⌘C 또는 항목 클릭"
    },
    "lab.m3.step3Hint": {
        "zh-Hant": "第 3 步：連按 ⌘V 逐項出列填表",
        "ko": "3단계: ⌘V로 차례대로 붙여넣기"
    },
    "lab.m3.sampleCity": {
        "zh-Hant": "台北市信義區",
        "ko": "서울특별시 강남구"
    },
    "lab.m3.field1": {
        "zh-Hant": "姓名",
        "ko": "이름"
    },
    "lab.m3.field2": {
        "zh-Hant": "信箱",
        "ko": "이메일"
    },
    "lab.m3.field3": {
        "zh-Hant": "城市",
        "ko": "지역"
    },
    "lab.m3.sourceHeader": {
        "zh-Hant": "1. 複製欄位送入佇列（按 ⌘C 或直接點擊）：",
        "ko": "1. 항목을 스택에 복사(⌘C 또는 클릭):"
    },
    "lab.m3.formHeader": {
        "zh-Hant": "2. 目標報名表單（連續按 ⌘V 逐格填入）：",
        "ko": "2. 대상 입력 폼(⌘V를 반복해서 누르기):"
    },
    "lab.m3.pasteNextButton": {
        "zh-Hant": "貼上下一項 (⌘V)",
        "ko": "다음 항목 붙여넣기(⌘V)"
    },
    "lab.m3.awaitingCmdV": {
        "zh-Hant": "待按 ⌘V 填入…",
        "ko": "⌘V 대기 중…"
    },
    "lab.m3.queueDrained": {
        "zh-Hant": "佇列已全部貼上完畢 ✓",
        "ko": "스택 항목 모두 붙여넣기 완료 ✓"
    },
    "lab.m3.stackClosed": {
        "zh-Hant": "貼上堆疊尚未開啟",
        "ko": "붙여넣기 스택이 닫혀 있습니다"
    },
    "lab.m1.sampleRichText": {
        "zh-Hant": "Q4 發布計畫 — 一鍵淨化多餘樣式",
        "ko": "Q4 출시 계획 — 서식 없이 깔끔하게 붙여넣기"
    },
    "lab.spatial.belowTimeline": {
        "zh-Hant": "↓ 直接在螢幕下方的真實時間軸中操作",
        "ko": "↓ 화면 아래 실제 타임라인에서 조작하세요"
    },
    "lab.spatial.hereAndBelow": {
        "zh-Hant": "在下方輸入框對比 · 連動底部真實時間軸",
        "ko": "아래 입력란에서 비교 · 실제 타임라인 연동"
    },
    "lab.spatial.rightStack": {
        "zh-Hant": "→ 螢幕右側滑出真實 Paste Stack 佇列",
        "ko": "→ 화면 오른쪽에 실제 붙여넣기 스택 표시"
    },
    "lab.capturePausedNotice": {
        "zh-Hant": "剪貼簿擷取已暫停 —— 恢復後範例複製才能進入真實面板。",
        "ko": "클립보드 캡처가 일시정지됨 — 재개해야 샘플이 실제 패널에 표시됩니다."
    },
    "lab.m0.liveSpaceLabel": {
        "zh-Hant": "彈出預覽氣泡",
        "ko": "미리보기 열기"
    },
    "lab.m0.liveEditLabel": {
        "zh-Hant": "修改文字並按 Esc 儲存",
        "ko": "텍스트 수정 후 Esc로 저장"
    },
    "lab.m0.focusTimeline": {
        "zh-Hant": "聚焦底部時間軸 ↓",
        "ko": "타임라인 포커스 ↓"
    },
    "lab.m0.liveSavedPrefix": {
        "zh-Hant": "已真實寫回底部時間軸卡片：",
        "ko": "실제 타임라인 카드에 저장됨:"
    },
    "lab.m0.liveCurrentPrefix": {
        "zh-Hant": "底部目前選取卡片：",
        "ko": "선택된 타임라인 카드:"
    },
    "lab.m1.tryRichFirst": {
        "zh-Hant": "對比體驗：",
        "ko": "비교:"
    },
    "lab.m1.vsPlain": {
        "zh-Hant": "帶樣式 vs",
        "ko": "서식 포함 vs"
    },
    "lab.m1.plainTag": {
        "zh-Hant": "純文字",
        "ko": "순수 텍스트"
    },
    "lab.clearBox": {
        "zh-Hant": "清空",
        "ko": "지우기"
    },
    "lab.m1.option1Badge": {
        "zh-Hant": "方式 1",
        "ko": "방법 1"
    },
    "lab.m1.option1Context": {
        "zh-Hant": "輸入框內：",
        "ko": "입력창:"
    },
    "lab.m1.option2Badge": {
        "zh-Hant": "方式 2",
        "ko": "방법 2"
    },
    "lab.m1.option2Context": {
        "zh-Hant": "選中下方時間軸卡片：",
        "ko": "타임라인 카드 선택 시:"
    },
    "lab.m1.option2Action": {
        "zh-Hant": "直接無格式貼上",
        "ko": "바로 순수 텍스트 붙여넣기"
    },
    "lab.m1.nowTryPlainHint": {
        "zh-Hant": "已帶樣式！再試純文字",
        "ko": "서식 확인! 이제 순수 텍스트"
    },
    "lab.m1.livePlaceholder": {
        "zh-Hant": "富文字已就緒！在此框試方式 1（⌘V 對比 ⌃⌘V），或點擊下方時間軸卡片按 ⇧↩ 試方式 2…",
        "ko": "서식 텍스트 준비 완료! 여기서 방법 1(⌘V vs ⌃⌘V)을 써보거나, 아래 타임라인 카드를 클릭해 ⇧↩(방법 2)을 눌러보세요…"
    },
    "lab.m2.livePromptPrefix": {
        "zh-Hant": "在下方時間軸按住",
        "ko": "아래 타임라인에서"
    },
    "lab.m2.livePromptMid": {
        "zh-Hant": "點選多張卡片，再按",
        "ko": "키를 누른 채 여러 카드를 클릭 후"
    },
    "lab.m2.liveCountZero": {
        "zh-Hant": "請至少點選 2 張",
        "ko": "2장 이상 선택"
    },
    "lab.m2.liveCountOne": {
        "zh-Hant": "已選 1 張 · 再點選 1 張",
        "ko": "1장 선택됨 · 1장 더 클릭"
    },
    "lab.m2.liveCountNeedMore": {
        "zh-Hant": "已選 %lld 項（請選至少 2 項）",
        "ko": "%lld개 선택됨(2개 이상 선택)"
    },
    "lab.m2.liveSelectionHeader": {
        "zh-Hant": "底部時間軸已選順序",
        "ko": "타임라인 선택 순서"
    },
    "lab.m2.liveEmptySelection": {
        "zh-Hant": "按住 ⌘ 點選下方時間軸卡片…",
        "ko": "아래 타임라인 카드를 ⌘-클릭하세요…"
    },
    "lab.m2.needTwoWarning": {
        "zh-Hant": "請先按住 ⌘ 點選至少 2 張卡片",
        "ko": "먼저 ⌘ 키를 누른 채 카드를 2장 이상 선택하세요"
    },
    "lab.m2.outputHeader": {
        "zh-Hant": "順序連貼輸出區",
        "ko": "순차 붙여넣기 결과"
    },
    "lab.m2.readyPressReturn": {
        "zh-Hant": "已就緒！按 Return 一次性貼入…",
        "ko": "준비 완료! Return 키로 순서대로 붙여넣기…"
    },
    "lab.m2.outputPlaceholder": {
        "zh-Hant": "所選卡片將按順序貼入此處…",
        "ko": "선택한 카드가 순서대로 여기에 입력됩니다…"
    },
    "lab.m3.liveQueueBadge": {
        "zh-Hant": "右側佇列：%lld 項 · %@",
        "ko": "오른쪽 스택: %lld개 · %@"
    },
    "lab.m3.copySourceLabel": {
        "zh-Hant": "點選或按 ⌘C 入列：",
        "ko": "스택에 복사(클릭 또는 ⌘C):"
    },
    "lab.m3.pressCmdVHere": {
        "zh-Hant": "點擊並按 ⌘V",
        "ko": "클릭 후 ⌘V"
    },
    "lab.axOptionalHint": {
        "zh-Hant": "跨外部應用自動貼上需開啟輔助使用權限。",
        "ko": "외부 앱으로 자동 붙여넣기에는 손쉬운 사용 권한이 필요합니다."
    },
    "lab.m0.footerTip": {
        "zh-Hant": "提示：對圖片卡按 Space 還可直接檢視與複製 OCR 辨識文字。",
        "ko": "팁: 이미지 카드에서 Space를 누르면 OCR 텍스트 탭도 바로 확인할 수 있습니다."
    },
    "lab.m1.footerTip": {
        "zh-Hant": "提示：⌃⌘V 只在本次貼上去除樣式，剪貼簿裡原本的富文字仍完整保留。",
        "ko": "팁: ⌃⌘V는 이번 한 번만 서식을 제거하며 원래 클립보드의 서식은 그대로 유지됩니다."
    },
    "lab.m2.footerTip": {
        "zh-Hant": "提示：多選後按 ⇧↩ 可將所有選取卡片一併轉為純文字連貼。",
        "ko": "팁: 다중 선택 후 ⇧↩를 누르면 선택한 모든 카드를 순수 텍스트로 붙여넣습니다."
    },
    "lab.m3.footerTip": {
        "zh-Hant": "提示：點擊螢幕右側佇列面板頂部的 ↑/↓ 按鈕可隨時切換 FIFO / LIFO 順序。",
        "ko": "팁: 오른쪽 스택 패널 상단의 ↑/↓ 버튼으로 FIFO / LIFO 순서를 전환할 수 있습니다."
    },
    "onboarding.v2.done.labTitle": {
        "zh-Hant": "繼續解鎖 4 項進階技巧",
        "ko": "4가지 고급 기능 이어서 체험하기"
    },
    "onboarding.v2.done.labSubtitle": {
        "zh-Hant": "在真實面板裡親手體驗 Space 預覽原地改字、⌃⌘V 純文字、⌘ 多選連貼與 ⇧⌘C 貼上佇列。",
        "ko": "실제 패널에서 Space 미리보기·⌘E 편집, ⌃⌘V 순수 텍스트, ⌘ 다중 선택, ⇧⌘C 붙여넣기 스택을 직접 실습해 보세요."
    },
    "onboarding.v2.done.labCTA": {
        "zh-Hant": "開始體驗",
        "ko": "실습 시작"
    },
    "whatsNew.v4.badge": {
        "zh-Hant": "全新互動體驗升級",
        "ko": "인터랙티브 경험 업데이트"
    },
    "whatsNew.v4.title": {
        "zh-Hant": "在真實面板中解鎖 4 項高頻進階技巧",
        "ko": "실제 패널에서 직접 익히는 4가지 고급 워크플로"
    },
    "whatsNew.v4.subtitle": {
        "zh-Hant": "你的剪貼簿歷史與偏好設定均完好保留。花 1 分鐘親手實作以下 4 項高階工作流（點擊任一卡片可直接跳轉體驗）：",
        "ko": "클립보드 기록과 설정은 그대로 안전하게 유지됩니다. 1분 동안 4가지 핵심 기능을 직접 체험해 보세요(카드를 클릭하면 바로 시작):"
    },
    "whatsNew.v4.card1Title": {
        "zh-Hant": "Space 預覽與 ⌘E 原地改字",
        "ko": "Space 미리보기 및 ⌘E 즉시 편집"
    },
    "whatsNew.v4.card1Subtitle": {
        "zh-Hant": "在時間軸上方彈出大號氣泡預覽，貼上前直接按 ⌘E 修改文字並儲存。",
        "ko": "타임라인 위에 큰 미리보기를 띄우고 붙여넣기 전에 ⌘E로 텍스트를 바로 수정합니다."
    },
    "whatsNew.v4.card2Title": {
        "zh-Hant": "⌃⌘V 單次純文字淨化",
        "ko": "⌃⌘V 일회성 서식 제거 붙여넣기"
    },
    "whatsNew.v4.card2Subtitle": {
        "zh-Hant": "一鍵剝離網頁與文件的花俏字級底色，同時完整保留原富文字剪貼簿。",
        "ko": "웹이나 문서의 화려한 서식만 한 번 제거하고 원래 서식 있는 클립보드는 유지합니다."
    },
    "whatsNew.v4.card3Title": {
        "zh-Hant": "⌘-點擊多選順序連貼",
        "ko": "⌘-클릭 다중 선택 순차 붙여넣기"
    },
    "whatsNew.v4.card3Subtitle": {
        "zh-Hant": "按住 ⌘ 在時間軸點選多張卡片，按 Return 一次性依序批次輸出。",
        "ko": "⌘ 키를 누른 채 여러 카드를 선택하고 Return으로 순서대로 한 번에 붙여넣습니다."
    },
    "whatsNew.v4.card4Title": {
        "zh-Hant": "⇧⌘C 連續貼上佇列",
        "ko": "⇧⌘C 연속 붙여넣기 스택"
    },
    "whatsNew.v4.card4Subtitle": {
        "zh-Hant": "開啟右側收集佇列連續複製多項，切到表單後只需連按 ⌘V 逐格填入。",
        "ko": "오른쪽 스택에 여러 항목을 복사해 두고 폼에서 ⌘V만 반복해 차례대로 입력합니다."
    },
    "whatsNew.v4.replayBasics": {
        "zh-Hant": "重溫 30 秒新版基礎引導",
        "ko": "30초 기본 가이드 다시 보기"
    },
    "whatsNew.v4.later": {
        "zh-Hant": "稍後再說",
        "ko": "나중에"
    },
    "whatsNew.v4.tryLabButton": {
        "zh-Hant": "體驗 4 項進階技巧 →",
        "ko": "4가지 고급 기능 체험하기 →"
    },
    "source.otherDevice": {
        "zh-Hant": "來自其他裝置",
        "ko": "다른 기기에서 복사됨"
    },
    "privacy.universalClipboardSection": {
        "zh-Hant": "通用剪貼簿（接力）",
        "ko": "공통 클립보드(Handoff)"
    },
    "privacy.universalClipboardToggle": {
        "zh-Hant": "記錄來自 iPhone 與 iPad 的通用剪貼簿",
        "ko": "iPhone 및 iPad의 공통 클립보드 기록"
    },
    "privacy.universalClipboardHint": {
        "zh-Hant": "兩部裝置須登入相同 Apple 帳號，並開啟 Wi-Fi、藍牙與「接力」。",
        "ko": "두 기기에서 동일한 Apple 계정, Wi-Fi, Bluetooth 및 Handoff가 켜져 있어야 합니다."
    },
    "privacy.openHandoffSettings": {
        "zh-Hant": "AirDrop 與接力…",
        "ko": "AirDrop 및 Handoff…"
    },
    "privacy.universalClipboardFooter": {
        "zh-Hant": "macOS 透過接續互通接收附近 iPhone 與 iPad 的複製內容。關閉後 Paste It 不再收錄遠端項目，不影響其他 App 的原生 ⌘V 貼上。",
        "ko": "macOS는 연속성 기능으로 근처 iPhone·iPad에서 복사한 항목을 전달합니다. 끄면 원격 항목을 기록하지 않으며 다른 앱의 기본 ⌘V 붙여넣기에는 영향을 주지 않습니다."
    },
    "privacy.pasteboardAccessReady": {
        "zh-Hant": "已允許讀取剪貼簿",
        "ko": "클립보드 읽기가 허용됨"
    },
    "privacy.pasteboardAccessReadyDetail": {
        "zh-Hant": "Paste It 可在背景正常擷取本機複製與通用剪貼簿傳入的內容。",
        "ko": "백그라운드에서 로컬 복사 항목과 공통 클립보드 항목을 정상적으로 기록할 수 있습니다."
    },
    "privacy.pasteboardAccessAsk": {
        "zh-Hant": "讀取剪貼簿時每次皆須確認",
        "ko": "클립보드 읽기 시 확인 요청됨"
    },
    "privacy.pasteboardAccessAskDetail": {
        "zh-Hant": "請在「隱私權與安全性 → 從其他 App 貼上」中將 Paste It 設為「永遠允許」，避免重複提示。",
        "ko": "반복 알림을 방지하려면 개인정보 보호 및 보안 → 다른 앱에서 붙여넣기에서 Paste It을 ‘항상 허용’으로 설정하세요."
    },
    "privacy.pasteboardAccessDenied": {
        "zh-Hant": "macOS 已封鎖剪貼簿讀取",
        "ko": "macOS에서 클립보드 읽기가 차단됨"
    },
    "privacy.pasteboardAccessDeniedDetail": {
        "zh-Hant": "請在「隱私權與安全性 → 從其他 App 貼上」中允許 Paste It，以擷取本機與 iPhone 接力複製內容。",
        "ko": "로컬 및 iPhone Handoff 복사본을 기록하려면 개인정보 보호 및 보안 → 다른 앱에서 붙여넣기에서 Paste It을 허용하세요."
    },
    "privacy.openPasteboardPrivacy": {
        "zh-Hant": "允許存取…",
        "ko": "접근 허용…"
    },
    "privacy.handoffDesyncTitle": {
        "zh-Hant": "macOS「接力」服務需要重新整理",
        "ko": "macOS Handoff 새로고침 필요"
    },
    "privacy.handoffDesyncDetail": {
        "zh-Hant": "macOS 曾在背景重啟剪貼簿服務，會導致 Mac 複製到 iPhone 暫停同步。請在系統設定中將「接力」關閉再重新開啟（或重新啟動 Mac）即可恢復。",
        "ko": "macOS 클립보드 서비스가 백그라운드에서 재시작되어 Mac → iPhone 동기화가 일시 중지되었습니다. 시스템 설정에서 Handoff를 껐다가 다시 켜거나 Mac을 재시동하면 복구됩니다."
    },
    "installLocation.alert.title": {
        "zh-Hant": "要將 Paste It 移到「應用程式」檔案夾嗎？",
        "ko": "Paste It을 ‘응용 프로그램’으로 이동할까요?"
    },
    "installLocation.alert.message": {
        "zh-Hant": "Paste It 目前從磁碟映像檔或暫存目錄執行。立即將它移至「應用程式」檔案夾並重新打開，以便自動更新與登入時打開正常運作。",
        "ko": "Paste It이 디스크 이미지 또는 임시 폴더에서 실행 중입니다. 자동 업데이트와 로그인 시 실행이 안정적으로 작동하도록 지금 ‘응용 프로그램’ 폴더로 이동하고 다시 엽니다."
    },
    "installLocation.updateBlocked.title": {
        "zh-Hant": "請先移至「應用程式」檔案夾再更新",
        "ko": "업데이트하려면 ‘응용 프로그램’으로 이동하세요"
    },
    "installLocation.updateBlocked.message": {
        "zh-Hant": "從磁碟映像檔或暫存目錄執行時無法安裝更新。立即將 Paste It 移至「應用程式」檔案夾即可重新打開並啟用更新。",
        "ko": "디스크 이미지 또는 임시 폴더에서 실행 중일 때는 업데이트를 설치할 수 없습니다. 지금 Paste It을 ‘응용 프로그램’으로 이동하면 다시 열어 업데이트를 활성화합니다."
    },
    "installLocation.alert.moveToApplications": {
        "zh-Hant": "移到「應用程式」檔案夾",
        "ko": "‘응용 프로그램’으로 이동"
    },
    "installLocation.alert.continueAnyway": {
        "zh-Hant": "暫時繼續使用",
        "ko": "그냥 계속하기"
    },
    "settings.launchAtLoginMoveHint": {
        "zh-Hant": "將 Paste It 移至「應用程式」檔案夾後即可啟用登入時打開與自動更新。",
        "ko": "로그인 시 실행과 자동 업데이트를 사용하려면 Paste It을 ‘응용 프로그램’ 폴더로 이동하세요."
    },
    "settings.githubTitle": {
        "zh-Hant": "在 GitHub 上開源",
        "ko": "GitHub 오픈소스 프로젝트"
    },
    "settings.githubSubtitle": {
        "zh-Hant": "MIT 授權條款 · 歡迎點亮 Star 或回報問題",
        "ko": "MIT 라이선스 · Star로 응원하거나 이슈 제보"
    },
    "settings.starOnGitHub": {
        "zh-Hant": "在 GitHub 點 Star",
        "ko": "GitHub에서 Star"
    },
    "settings.shortcut.pressKeys": {
        "zh-Hant": "請按下快捷鍵…",
        "ko": "단축키를 누르세요…"
    },
    "settings.shortcut.clickToRecord": {
        "zh-Hant": "點擊修改快捷鍵",
        "ko": "클릭하여 단축키 변경"
    },
    "settings.shortcut.escToCancel": {
        "zh-Hant": "按 Esc 取消",
        "ko": "Esc 키로 취소"
    },
    "settings.shortcut.resetOne": {
        "zh-Hant": "恢復預設快捷鍵",
        "ko": "기본 단축키로 복원"
    },
    "settings.shortcut.resetAll": {
        "zh-Hant": "全部恢復預設",
        "ko": "기본값 복원"
    },
    "settings.shortcut.error.missingModifier": {
        "zh-Hant": "請包含 ⌘、⌃ 或 ⌥ 修飾鍵（或使用 F1–F20 功能鍵）。",
        "ko": "⌘, ⌃ 또는 ⌥ 보조키를 포함하세요(F1–F20 기능키는 단독 사용 가능)."
    },
    "settings.shortcut.error.unsupportedKey": {
        "zh-Hant": "該按鍵不支援作為全域快捷鍵。",
        "ko": "이 키는 전역 단축키로 사용할 수 없습니다."
    },
    "settings.shortcut.error.reserved": {
        "zh-Hant": "該快捷鍵為系統或通用編輯保留鍵，無法佔用。",
        "ko": "이 단축키는 macOS 또는 표준 편집용으로 예약되어 있습니다."
    },
    "settings.shortcut.error.conflict": {
        "zh-Hant": "與「%@」衝突，請換一個快捷鍵。",
        "ko": "‘%@’에서 이미 사용 중입니다. 다른 단축키를 선택하세요."
    },
    "settings.shortcut.error.registerFailed": {
        "zh-Hant": "系統無法註冊該快捷鍵（可能已被系統或其他 App 佔用），已保留 %@。",
        "ko": "단축키를 등록할 수 없습니다(macOS 또는 다른 앱에서 사용 중일 수 있음). %@ 유지됨."
    },
    "settings.plainTextFootnoteDynamic": {
        "zh-Hant": "%@ 會以純文字貼上一次，然後恢復原剪貼簿（自動貼上需要輔助使用權限）。在時間軸中，⇧↩ 可將選取項目貼上為純文字。",
        "ko": "%@ 는 일반 텍스트로 한 번 붙여넣은 뒤 원래 클립보드를 복원합니다(자동 붙여넣기에는 손쉬운 사용 권한 필요). 타임라인에서는 ⇧↩ 로 선택 항목을 일반 텍스트로 붙여넣습니다."
    },
    "settings.stackFootnoteDynamic": {
        "zh-Hant": "%@ 可開啟或關閉貼上堆疊。當堆疊中有內容時，在任意 App 中按 ⌘V 會貼上下一項（需要輔助使用權限）。執行控制位於堆疊面板與 ⋯ 選單中。",
        "ko": "%@ 로 붙여넣기 스택을 열거나 닫습니다. 스택에 항목이 있으면 어떤 앱에서든 ⌘V 로 다음 항목을 붙여넣습니다(손쉬운 사용 권한 필요). 실행 제어는 스택 패널과 ⋯ 메뉴에 있습니다."
    },
    "settings.guidePracticeSubtitleDynamic": {
        "zh-Hant": "體驗複製、用 %@ 開啟時間軸並貼上到即時練習框。",
        "ko": "복사하고 %@ 로 열어 연습 입력창에 붙여넣는 과정을 체험해 보세요."
    },
    "stack.closeHelpDynamic": {
        "zh-Hant": "關閉貼上堆疊 (%@)",
        "ko": "붙여넣기 스택 닫기 (%@)"
    },
    "onboarding.v2.open.subtitleDynamic": {
        "zh-Hant": "游標已在輸入框中閃爍。按下 %@ 喚出 Paste It。",
        "ko": "입력창 안에서 커서가 깜빡이고 있습니다. %@ 를 눌러 Paste It을 여세요."
    },
    "onboarding.v2.done.subtitleDynamic": {
        "zh-Hant": "已完成複製、用 %@ 喚出並貼上。Paste It 會在選單列安靜執行。",
        "ko": "복사, %@ 열기, 붙여넣기를 마쳤습니다. Paste It은 메뉴 막대에서 조용히 실행됩니다."
    },
    "onboarding.v2.open.inlinePromptDynamic": {
        "zh-Hant": "現在按下 %@ 開啟 Paste It：",
        "ko": "이제 %@ 를 눌러 Paste It을 여세요:"
    },
    "onboarding.v2.focus.inlineBeforeFocusDynamic": {
        "zh-Hant": "點擊上方輸入框後，按下 %@：",
        "ko": "위 입력창을 클릭한 뒤 %@ 를 누르세요:"
    },
    "onboarding.v2.open.conflictDynamic": {
        "zh-Hant": "%@ 可能已被其他 App 佔用。",
        "ko": "%@ 는 다른 앱에서 사용 중일 수 있습니다."
    },
    "settings.tab.shortcuts": {
        "zh-Hant": "快捷鍵",
        "ko": "단축키"
    },
    "settings.shortcuts.globalHeader": {
        "zh-Hant": "全域快捷鍵",
        "ko": "전역 단축키"
    },
    "settings.shortcuts.inAppHeader": {
        "zh-Hant": "時間軸與選單",
        "ko": "타임라인 및 메뉴"
    },
    "settings.shortcuts.quickPaste": {
        "zh-Hant": "快速取用第 1–9 項",
        "ko": "항목 1–9 붙여넣기"
    },
    "settings.shortcuts.plainPasteSelected": {
        "zh-Hant": "選取項目貼上為純文字",
        "ko": "선택 항목을 일반 텍스트로 붙여넣기"
    },
    "settings.shortcuts.quickPreview": {
        "zh-Hant": "快速預覽",
        "ko": "빠른 미리 보기"
    },
    "settings.shortcuts.editClip": {
        "zh-Hant": "編輯選取項目",
        "ko": "선택 항목 편집"
    },
    "settings.shortcuts.searchHistory": {
        "zh-Hant": "搜尋歷史",
        "ko": "기록 검색"
    },
    "settings.shortcuts.undoRemoval": {
        "zh-Hant": "復原刪除",
        "ko": "삭제 실행 취소"
    },
    "settings.shortcut.edit": {
        "zh-Hant": "編輯",
        "ko": "편집"
    },
    "settings.shortcuts.globalHint": {
        "zh-Hant": "點擊「編輯」即可錄製新的快捷鍵組合。",
        "ko": "편집을 클릭하여 새 단축키 조합을 기록합니다."
    },
    "settings.shortcuts.inAppFooter": {
        "zh-Hant": "用於瀏覽、預覽和編輯剪貼內容的內建快捷鍵。",
        "ko": "클립을 탐색, 미리 보기 및 편집하는 기본 단축키입니다."
    },
    "time.justNow": {
        "zh-Hant": "剛剛",
        "ko": "방금"
    },
    "time.minutesAgo": {
        "zh-Hant": "%lld 分鐘前",
        "ko": "%lld분 전"
    },
    "time.hoursAgo": {
        "zh-Hant": "%lld 小時前",
        "ko": "%lld시간 전"
    },
    "time.daysAgo": {
        "zh-Hant": "%lld 天前",
        "ko": "%lld일 전"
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
