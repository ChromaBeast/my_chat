import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme.dart';

class VoiceSelector extends StatelessWidget {
  final List<dynamic> voices;
  final RxString selectedVoice;

  const VoiceSelector({
    super.key,
    required this.voices,
    required this.selectedVoice,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.darkTheme;

    return Obx(() {
      if (voices.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: CircularProgressIndicator(color: theme.colorScheme.primary),
          ),
        );
      }
      return Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Material(
            color: Colors.transparent,
            child: DropdownButtonFormField<String>(
              value: selectedVoice.value.isNotEmpty
                  ? selectedVoice.value
                  : null,
              isDense: true,
              itemHeight: null,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.record_voice_over_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              dropdownColor: const Color(0xFF1E1E1E),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              isExpanded: true,
              items: voices.map<DropdownMenuItem<String>>((voice) {
                final name = voice['name'] ?? '';
                final lang = voice['locale'] ?? '';
                return DropdownMenuItem<String>(
                  value: name,
                  child: VoiceSelectorItem(
                    name: name,
                    language: VoiceUtils.getLanguageName(lang),
                    theme: theme,
                  ),
                );
              }).toList(),
              selectedItemBuilder: (context) {
                return voices.map((voice) {
                  final name = voice['name'] ?? '';
                  final lang = voice['locale'] ?? '';
                  return VoiceSelectorItem(
                    name: name,
                    language: VoiceUtils.getLanguageName(lang),
                    theme: theme,
                  );
                }).toList();
              },
              onChanged: (value) {
                if (value != null) {
                  selectedVoice.value = value;
                }
              },
            ),
          ),
        ),
      );
    });
  }
}

class VoiceSelectorItem extends StatelessWidget {
  final String name;
  final String language;
  final ThemeData theme;

  const VoiceSelectorItem({
    super.key,
    required this.name,
    required this.language,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment:
          MainAxisAlignment.center, // Center vertically in the available space
      mainAxisSize: MainAxisSize.min, // Wrap content height
      children: [
        Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          language,
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class VoiceUtils {
  static String getLanguageName(String locale) {
    const languageMap = {
      'en-IN': 'English (India)',
      'en-US': 'English (United States)',
      'en-GB': 'English (UK)',
      'hi-IN': 'Hindi (India)',
      'fr-FR': 'French (France)',
      'es-ES': 'Spanish (Spain)',
      'de-DE': 'German (Germany)',
      'it-IT': 'Italian (Italy)',
      'ja-JP': 'Japanese',
      'ko-KR': 'Korean',
      'zh-CN': 'Chinese (Mandarin)',
      'ru-RU': 'Russian',
      'pt-BR': 'Portuguese (Brazil)',
      'ar-SA': 'Arabic (Saudi Arabia)',
    };
    return languageMap[locale] ?? locale;
  }
}
