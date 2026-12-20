enum AppThemeMode { system, light, dark }

enum AppLanguage { system, vi, en }

typedef AppSettings = ({AppThemeMode theme, AppLanguage language});

const defaultSettings = (theme: AppThemeMode.system, language: AppLanguage.vi);
