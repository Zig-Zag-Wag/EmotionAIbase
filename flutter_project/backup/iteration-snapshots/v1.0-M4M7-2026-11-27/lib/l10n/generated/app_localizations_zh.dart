// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get commonAppName => '底座参考应用';

  @override
  String get commonBack => '返回';

  @override
  String get commonRetry => '重试';

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '保存';

  @override
  String get commonClose => '关闭';

  @override
  String get commonNotAvailable => '该界面将在后续模块实现。';

  @override
  String get commonCreate => '新建';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonDelete => '删除';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonAll => '全部';

  @override
  String get commonAdd => '添加';

  @override
  String get commonOptional => '可选';

  @override
  String get commonPreview => '试听';

  @override
  String get commonLanguage => '语言';

  @override
  String get commonEnglish => 'English';

  @override
  String get commonChinese => '中文';

  @override
  String get commonPreset => '预设';

  @override
  String get commonCustom => '原创';

  @override
  String get commonDemo => '演示';

  @override
  String get commonName => '名称';

  @override
  String commonItemsCount(Object count) {
    return '$count 项';
  }

  @override
  String get commonUnsavedChanges => '有未保存的改动，确定放弃吗？';

  @override
  String get commonDiscard => '放弃';

  @override
  String get commonKeepEditing => '继续编辑';

  @override
  String get pageOverview => '能力总览';

  @override
  String get pageSession => '语音会话';

  @override
  String get pageCharacters => '角色列表';

  @override
  String get pageCharacterEditor => '角色编辑器';

  @override
  String get pageVoiceTone => '音色与语气';

  @override
  String get pageHabits => '习惯设定';

  @override
  String get pageMemory => '记忆空间';

  @override
  String get pageUnlocks => '解锁管理';

  @override
  String get pageSettings => '设置';

  @override
  String get pageExtensionGuide => '扩展指南';

  @override
  String get pageNotFound => '页面不存在';

  @override
  String get capabilityVoiceSession => '语音会话';

  @override
  String get capabilityTimbre => '音色';

  @override
  String get capabilityMemory => '记忆';

  @override
  String get capabilityCharacter => '角色设定';

  @override
  String get capabilityTone => '语气设定';

  @override
  String get capabilityHabits => '习惯设定';

  @override
  String get capabilityCharacterUnlock => '角色解锁';

  @override
  String get capabilityMemoryUnlock => '记忆空间解锁';

  @override
  String get capDescVoice => '语音识别→回复→语音播放闭环';

  @override
  String get capDescTimbre => '每角色独立声线标识';

  @override
  String get capDescMemory => '五类沉淀、取用与导出';

  @override
  String get capDescCharacter => '六要素人格卡';

  @override
  String get capDescTone => '说话风格，与音色分离';

  @override
  String get capDescHabits => '口癖与用户偏好';

  @override
  String get capDescCharacterUnlock => '可配置的角色可用状态';

  @override
  String get capDescMemoryUnlock => '空间容量与分组';

  @override
  String get adapterLocal => '本地（无需 Key）';

  @override
  String get adapterRemote => '真实适配器';

  @override
  String get adapterDegraded => '已降级';

  @override
  String get overviewHeroTitle => '八项能力，端到端跑通';

  @override
  String get overviewHeroSubtitle => '参考实现 v2';

  @override
  String get overviewAdapterCard => '当前适配器';

  @override
  String get overviewGuideLink => '查看派生指南';

  @override
  String get overviewStatusReady => '已跑通';

  @override
  String get personaLover => '恋人';

  @override
  String get personaCaregiver => '保姆';

  @override
  String get personaTeacher => '老师';

  @override
  String get personaFriend => '朋友';

  @override
  String get personaCustom => '原创';

  @override
  String get charFilterAll => '全部人格';

  @override
  String get charLocked => '已锁定';

  @override
  String get charEnter => '进入';

  @override
  String get charDeleteConfirm => '确定删除该角色？此操作不可撤销。';

  @override
  String get charEmptyTitle => '还没有角色';

  @override
  String get editorNew => '新建角色';

  @override
  String get editorEdit => '编辑角色';

  @override
  String get fieldName => '姓名';

  @override
  String get fieldPersonality => '性格';

  @override
  String get fieldToneRef => '口吻';

  @override
  String get fieldBackstory => '背景故事';

  @override
  String get fieldRelationship => '关系设定';

  @override
  String get fieldGoals => '目标';

  @override
  String get fieldTaboos => '禁忌';

  @override
  String get editorPersonaPresets => '人格预设';

  @override
  String get editorExtendedFields => '派生应用扩展字段';

  @override
  String get editorLinkedSettings => '关联设定';

  @override
  String get editorRequired => '姓名必填';

  @override
  String get editorSaveFailed => '保存失败，草稿已保留。';

  @override
  String get editorNameHint => '例如：小雨';

  @override
  String get sessionListening => '聆听中...';

  @override
  String get sessionProcessing => '思考中...';

  @override
  String get sessionSpeaking => '回应中...';

  @override
  String get sessionIdle => '点麦克风或输入文字';

  @override
  String get sessionDone => '完成';

  @override
  String sessionAudioPaths(Object asr, Object tts) {
    return '音频：TTS $tts / ASR $asr';
  }

  @override
  String get sessionOn => '开';

  @override
  String get sessionOff => '关';

  @override
  String get sessionInterrupt => '打断';

  @override
  String get sessionMicStart => '开始收音';

  @override
  String get sessionMicStop => '结束收音';

  @override
  String get sessionTypeHint => '输入消息';

  @override
  String get sessionSend => '发送';

  @override
  String get sessionNoCharacter => '请先创建角色';

  @override
  String get sessionTtsDegraded => 'TTS 不可用 — 仅文本';

  @override
  String get sessionAsrDegraded => '麦克风不可用 — 请用文字';

  @override
  String get sessionTimbreTone => '音色与语气';

  @override
  String get memSpaceDefault => '默认空间';

  @override
  String get memSpaceIntimate => '亲密空间（锁定）';

  @override
  String get memFilterAll => '全部分类';

  @override
  String get memCategoryUserFact => '用户事实';

  @override
  String get memCategoryRelationship => '关系状态';

  @override
  String get memCategoryEmotion => '情绪偏好';

  @override
  String get memCategoryHistory => '互动历史';

  @override
  String get memCategoryExperience => '角色经历';

  @override
  String get memStatusActive => '有效';

  @override
  String get memStatusOutdated => '过时';

  @override
  String get memStatusCorrected => '已修正';

  @override
  String get memSource => '来源会话';

  @override
  String memSummary(Object count) {
    return '当前空间：$count 项';
  }

  @override
  String get memMarkOutdated => '标记过时';

  @override
  String get memSelfCorrect => '自我修正';

  @override
  String get memSelfCorrectHint => '修正后的内容';

  @override
  String get memExport => '导出';

  @override
  String get memExportSheet => '选择导出范围';

  @override
  String get memExportAll => '全部数据';

  @override
  String get memExportCurrent => '当前空间';

  @override
  String get memGenerate => '生成 JSON';

  @override
  String get memCopyJson => '复制 JSON';

  @override
  String get memLocked => '空间未解锁';

  @override
  String get memExportCharacters => '角色卡';

  @override
  String get setLanguage => '语言';

  @override
  String get setAdapter => '适配器模式';

  @override
  String get setAdapterHint => '真实适配器由派生应用接入，底座无需 Key。';

  @override
  String get setPersonaPreset => '默认人格预设';

  @override
  String get setDeleteData => '删除全部本地数据';

  @override
  String get setDeleteConfirm => '删除全部本地角色、记忆与设置？';

  @override
  String get setAbout => '参考实现 v2 - Flutter 3.44.9';

  @override
  String get setVoiceToneLink => '音色与语气设定';

  @override
  String get setHabitsLink => '习惯设定';

  @override
  String get setGuideLink => '扩展点说明';

  @override
  String get setRemoteFallbackHint => '真实适配器失败 — 已切回本地实现。';

  @override
  String get vtTimbre => '音色';

  @override
  String get vtTone => '语气';

  @override
  String get vtVoice => '声线';

  @override
  String get vtSystemDefault => '系统默认';

  @override
  String get vtRate => '语速';

  @override
  String get vtPitch => '音高';

  @override
  String get vtPreview => '试听';

  @override
  String get vtSeparationHint => '音色与语气按角色独立存储。';

  @override
  String get vtGentle => '温柔';

  @override
  String get vtCheerful => '活泼';

  @override
  String get vtCalm => '平静';

  @override
  String get vtNoCharacter => '请先选择角色';

  @override
  String get hbCharacterHabits => '角色习惯';

  @override
  String get hbUserPrefs => '用户偏好习惯';

  @override
  String get hbAdd => '添加习惯';

  @override
  String get hbInputHint => '习惯内容';

  @override
  String get hbConflict => '重复条目已跳过（优先级较低）。';

  @override
  String get hbSyncHint => '用户偏好习惯同步至记忆（C3）。';

  @override
  String get hbEmpty => '还没有习惯';

  @override
  String get ulCharacters => '角色';

  @override
  String get ulSpaces => '记忆空间';

  @override
  String get ulStatusLocked => '已锁定';

  @override
  String get ulStatusUnlocked => '已解锁';

  @override
  String get ulStatusEvaluating => '判定中...';

  @override
  String get ulConditionAlwaysLocked => '始终锁定（示例）';

  @override
  String get ulConditionAlwaysUnlocked => '始终解锁（示例）';

  @override
  String get ulDemoToggle => '演示条件开关';

  @override
  String get ulDemoSatisfied => '条件满足';

  @override
  String get ulDemoUnsatisfied => '条件不满足';

  @override
  String get ulDetail => '详情';

  @override
  String get ulNoPaywallHint => '底座不实现计费；条件来源由派生应用注入。';

  @override
  String get ulTargetCharacter => '角色';

  @override
  String get ulTargetSpace => '空间';

  @override
  String get ulMechanism => '仅机制演示 — 无购买入口';

  @override
  String get guideHero => '从底座派生你的应用';

  @override
  String get guideDelivery => '交付：foundation 包 + 参考 App';

  @override
  String get guidePortMap => '能力到端口映射';

  @override
  String get guideStable => '稳定扩展点';

  @override
  String get guideUnstable => '不建议改动';

  @override
  String get guideSteps => '派生四步';

  @override
  String get guideEntry => '以 foundation.dart 为唯一入口';

  @override
  String get guidePersonas => '人格示例';

  @override
  String get fallbackLoading => '加载中...';

  @override
  String get fallbackEmptyCharacters => '还没有角色，新建一个开始吧';

  @override
  String get fallbackEmptyMemories => '还没有记忆，聊几句沉淀记忆吧';

  @override
  String get fallbackEmptySpaces => '还没有记忆空间';

  @override
  String get fallbackEmptyMessages => '还没有消息';

  @override
  String get fallbackErrorGeneric => '出错了，请重试';

  @override
  String get fallbackNetworkUnavailable => '网络不可用，正在使用本地数据';

  @override
  String get fallbackAdapterLocalFailed => '本地能力调用失败，仍可文字输入';

  @override
  String get fallbackAdapterRemoteFailed => '已切换到本地实现';

  @override
  String get fallbackPermissionMicrophoneDenied => '麦克风权限被拒绝，仍可文字输入';

  @override
  String get fallbackUnlockLocked => '未解锁，查看解锁条件';

  @override
  String get fallbackExportFailed => '导出失败，本地数据未丢失';

  @override
  String get fallbackConfigInvalid => '配置无效，已回退默认值';

  @override
  String get fallbackNotFoundTitle => '这里什么都没有';

  @override
  String get fallbackNotFoundMessage => '该路由不存在，请返回能力总览';
}
