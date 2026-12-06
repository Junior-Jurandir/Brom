import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Brom'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Companheiro de D&D 5e (SRD 5.1) e Mestre IA'**
  String get appSubtitle;

  /// No description provided for @navHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get navHome;

  /// No description provided for @navCharacters.
  ///
  /// In pt, this message translates to:
  /// **'Personagens'**
  String get navCharacters;

  /// No description provided for @navCompendium.
  ///
  /// In pt, this message translates to:
  /// **'Compêndio'**
  String get navCompendium;

  /// No description provided for @navCampaigns.
  ///
  /// In pt, this message translates to:
  /// **'Campanhas'**
  String get navCampaigns;

  /// No description provided for @navBrom.
  ///
  /// In pt, this message translates to:
  /// **'Brom'**
  String get navBrom;

  /// No description provided for @homeGreetingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo à lareira, viajante'**
  String get homeGreetingTitle;

  /// No description provided for @homeGreetingBody.
  ///
  /// In pt, this message translates to:
  /// **'O Brom está sendo preparado para a sua mesa com as regras do SRD 5.1 em português.'**
  String get homeGreetingBody;

  /// No description provided for @homeActiveSourcesCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fontes de conteúdo'**
  String get homeActiveSourcesCardTitle;

  /// No description provided for @homeActiveSourcesSummary.
  ///
  /// In pt, this message translates to:
  /// **'SRD 5.1 ativo (base padrão)'**
  String get homeActiveSourcesSummary;

  /// No description provided for @homeOpenSources.
  ///
  /// In pt, this message translates to:
  /// **'Gerenciar fontes'**
  String get homeOpenSources;

  /// No description provided for @homeOpenSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get homeOpenSettings;

  /// No description provided for @homeOpenAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre e licenças'**
  String get homeOpenAbout;

  /// No description provided for @sourcesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fontes de conteúdo'**
  String get sourcesTitle;

  /// No description provided for @sourcesBuiltInLabel.
  ///
  /// In pt, this message translates to:
  /// **'Embutida'**
  String get sourcesBuiltInLabel;

  /// No description provided for @sourcesSrdDescription.
  ///
  /// In pt, this message translates to:
  /// **'System Reference Document 5.1 (D&D 5e 2014) em pt-BR sob licença CC-BY-4.0.'**
  String get sourcesSrdDescription;

  /// No description provided for @sourcesImportHint.
  ///
  /// In pt, this message translates to:
  /// **'No marco M1 você poderá importar pacotes adicionais (.brompack.json) e gerenciar o Meu Conteúdo.'**
  String get sourcesImportHint;

  /// No description provided for @charactersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Personagens'**
  String get charactersTitle;

  /// No description provided for @charactersEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum personagem ainda'**
  String get charactersEmptyTitle;

  /// No description provided for @charactersEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'O construtor guiado de fichas (SRD 5.1) chegará no marco M2.'**
  String get charactersEmptyBody;

  /// No description provided for @compendiumTitle.
  ///
  /// In pt, this message translates to:
  /// **'Compêndio'**
  String get compendiumTitle;

  /// No description provided for @compendiumTabSpells.
  ///
  /// In pt, this message translates to:
  /// **'Magias'**
  String get compendiumTabSpells;

  /// No description provided for @compendiumTabItems.
  ///
  /// In pt, this message translates to:
  /// **'Itens'**
  String get compendiumTabItems;

  /// No description provided for @compendiumSpellsEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'As 319 magias do SRD 5.1 em pt-BR e a criação de magias personalizadas entram no marco M1.'**
  String get compendiumSpellsEmptyBody;

  /// No description provided for @compendiumItemsEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'O catálogo de armas, armaduras e itens mágicos em pt-BR entra no marco M1.'**
  String get compendiumItemsEmptyBody;

  /// No description provided for @campaignsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Campanhas'**
  String get campaignsTitle;

  /// No description provided for @campaignsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma campanha registrada'**
  String get campaignsEmptyTitle;

  /// No description provided for @campaignsEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'O registro de campanhas, diário de sessões e vínculo de fichas entra no marco M5.'**
  String get campaignsEmptyBody;

  /// No description provided for @bromTitle.
  ///
  /// In pt, this message translates to:
  /// **'Brom · Mestre IA'**
  String get bromTitle;

  /// No description provided for @bromQuote.
  ///
  /// In pt, this message translates to:
  /// **'\"Puxe uma cadeira, viajante. A lareira ainda tem brasas, e eu ainda tenho histórias.\"'**
  String get bromQuote;

  /// No description provided for @bromSetupHint.
  ///
  /// In pt, this message translates to:
  /// **'As sessões solo com o Brom e a configuração de chaves (Groq, Hugging Face e Anthropic) entram no marco M6.'**
  String get bromSetupHint;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @settingsThemeSection.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get settingsThemeSection;

  /// No description provided for @settingsThemeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro (Pergaminho)'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro (Noite)'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Seguir sistema'**
  String get settingsThemeSystem;

  /// No description provided for @settingsUnitsSection.
  ///
  /// In pt, this message translates to:
  /// **'Unidades de medida'**
  String get settingsUnitsSection;

  /// No description provided for @settingsUnitsMetric.
  ///
  /// In pt, this message translates to:
  /// **'Métrico (1,5 m / 0,5 kg)'**
  String get settingsUnitsMetric;

  /// No description provided for @settingsUnitsImperial.
  ///
  /// In pt, this message translates to:
  /// **'Imperial (5 ft / 1 lb)'**
  String get settingsUnitsImperial;

  /// No description provided for @settingsAboutTile.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Brom e licenças'**
  String get settingsAboutTile;

  /// No description provided for @aboutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Brom'**
  String get aboutTitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Versão 0.1.0 (Fundação M0)'**
  String get aboutVersionLabel;

  /// No description provided for @aboutSrdLicenseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Licença SRD 5.1 (CC-BY-4.0)'**
  String get aboutSrdLicenseTitle;

  /// No description provided for @aboutSrdLicenseBody.
  ///
  /// In pt, this message translates to:
  /// **'Este aplicativo utiliza material do System Reference Document 5.1 (\"SRD 5.1\") da Wizards of the Coast LLC, licenciado sob Creative Commons Attribution 4.0 International (CC-BY-4.0).'**
  String get aboutSrdLicenseBody;

  /// No description provided for @aboutTranslationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tradução pt-BR'**
  String get aboutTranslationTitle;

  /// No description provided for @aboutTranslationBody.
  ///
  /// In pt, this message translates to:
  /// **'Traduções baseadas no módulo decito/dnd5e-pt-br (decito, java3040, MagelaCE), usadas com permissão.'**
  String get aboutTranslationBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
