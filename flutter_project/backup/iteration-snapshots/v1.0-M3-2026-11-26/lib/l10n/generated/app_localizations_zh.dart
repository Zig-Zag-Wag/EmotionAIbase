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
  String commonItemsCount(Object count) {
    return '$count 项';
  }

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
  String get adapterLocal => '本地（无需 Key）';

  @override
  String get adapterRemote => '真实适配器';

  @override
  String get adapterDegraded => '已降级';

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
