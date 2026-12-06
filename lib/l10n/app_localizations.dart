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

  /// No description provided for @commonSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get commonConfirm;

  /// No description provided for @commonClearFilters.
  ///
  /// In pt, this message translates to:
  /// **'Limpar filtros'**
  String get commonClearFilters;

  /// No description provided for @commonAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get commonAll;

  /// No description provided for @commonYes.
  ///
  /// In pt, this message translates to:
  /// **'Sim'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get commonNo;

  /// No description provided for @commonErrorLoading.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar conteúdo.'**
  String get commonErrorLoading;

  /// No description provided for @badgeSrd.
  ///
  /// In pt, this message translates to:
  /// **'SRD'**
  String get badgeSrd;

  /// No description provided for @badgeCustomSpell.
  ///
  /// In pt, this message translates to:
  /// **'Personalizada'**
  String get badgeCustomSpell;

  /// No description provided for @badgeCustomItem.
  ///
  /// In pt, this message translates to:
  /// **'Personalizado'**
  String get badgeCustomItem;

  /// No description provided for @badgeMyContent.
  ///
  /// In pt, this message translates to:
  /// **'Meu Conteúdo'**
  String get badgeMyContent;

  /// No description provided for @badgeEnglishFallback.
  ///
  /// In pt, this message translates to:
  /// **'EN'**
  String get badgeEnglishFallback;

  /// No description provided for @onboardingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao Brom'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu companheiro de D&D 5e offline-first e Mestre IA.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingSrdTitle.
  ///
  /// In pt, this message translates to:
  /// **'Regras SRD 5.1 embutidas'**
  String get onboardingSrdTitle;

  /// No description provided for @onboardingSrdBody.
  ///
  /// In pt, this message translates to:
  /// **'O Brom traz o System Reference Document 5.1 (D&D 5e 2014) em português sob licença CC-BY-4.0, com 319 magias e centenas de itens.'**
  String get onboardingSrdBody;

  /// No description provided for @onboardingPacksTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo adicional e homebrew'**
  String get onboardingPacksTitle;

  /// No description provided for @onboardingPacksBody.
  ///
  /// In pt, this message translates to:
  /// **'Livros protegidos não vêm no app, mas você pode importar pacotes próprios ou da sua mesa (.brompack.json) e criar magias/itens personalizados.'**
  String get onboardingPacksBody;

  /// No description provided for @onboardingBackupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tudo salvo no seu dispositivo'**
  String get onboardingBackupTitle;

  /// No description provided for @onboardingBackupBody.
  ///
  /// In pt, this message translates to:
  /// **'Não há servidor ou conta. Especialmente no navegador, lembre-se de exportar backups periodicamente para não perder suas fichas.'**
  String get onboardingBackupBody;

  /// No description provided for @onboardingImportOptional.
  ///
  /// In pt, this message translates to:
  /// **'Importar pacote (.brompack.json)'**
  String get onboardingImportOptional;

  /// No description provided for @onboardingStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar aventura'**
  String get onboardingStart;

  /// No description provided for @homeGreetingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo à lareira, viajante'**
  String get homeGreetingTitle;

  /// No description provided for @homeGreetingBody.
  ///
  /// In pt, this message translates to:
  /// **'Consulte o compêndio em português, gerencie suas fontes de conteúdo e prepare seus heróis.'**
  String get homeGreetingBody;

  /// No description provided for @homeActiveSourcesCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fontes de conteúdo'**
  String get homeActiveSourcesCardTitle;

  /// No description provided for @homeActiveSourcesSummary.
  ///
  /// In pt, this message translates to:
  /// **'{activePacks} fontes ativas · {spellsCount} magias · {itemsCount} itens'**
  String homeActiveSourcesSummary(
    int activePacks,
    int spellsCount,
    int itemsCount,
  );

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

  /// No description provided for @sourcesInstalledSection.
  ///
  /// In pt, this message translates to:
  /// **'Fontes disponíveis no dispositivo'**
  String get sourcesInstalledSection;

  /// No description provided for @sourcesCatalogSection.
  ///
  /// In pt, this message translates to:
  /// **'Catálogo de fontes conhecidas (5e 2014)'**
  String get sourcesCatalogSection;

  /// No description provided for @sourcesCatalogHint.
  ///
  /// In pt, this message translates to:
  /// **'Livros comerciais não vêm embutidos. O status muda automaticamente se você importar um pacote correspondente.'**
  String get sourcesCatalogHint;

  /// No description provided for @sourcesBuiltInLabel.
  ///
  /// In pt, this message translates to:
  /// **'Embutida'**
  String get sourcesBuiltInLabel;

  /// No description provided for @sourcesImportedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Importada'**
  String get sourcesImportedLabel;

  /// No description provided for @sourcesNotAvailableLabel.
  ///
  /// In pt, this message translates to:
  /// **'Não disponível (importe um pacote)'**
  String get sourcesNotAvailableLabel;

  /// No description provided for @sourcesImportButton.
  ///
  /// In pt, this message translates to:
  /// **'Importar pacote (.brompack.json)'**
  String get sourcesImportButton;

  /// No description provided for @sourcesImportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Pacote \"{name}\" importado ({spells} magias, {items} itens).'**
  String sourcesImportSuccess(String name, int spells, int items);

  /// No description provided for @sourcesImportErrorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível importar o pacote'**
  String get sourcesImportErrorTitle;

  /// No description provided for @sourcesOverwriteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pacote já existente'**
  String get sourcesOverwriteTitle;

  /// No description provided for @sourcesOverwriteBody.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um pacote com o mesmo identificador (\"{name}\"). Deseja substituí-lo?'**
  String sourcesOverwriteBody(Object name);

  /// No description provided for @sourcesDeletePackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Remover pacote importado?'**
  String get sourcesDeletePackTitle;

  /// No description provided for @sourcesDeletePackBody.
  ///
  /// In pt, this message translates to:
  /// **'As entradas de \"{name}\" deixarão de aparecer no compêndio e em fichas que dependam dele.'**
  String sourcesDeletePackBody(Object name);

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

  /// No description provided for @compendiumSearchSpellsHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar magia (pt-BR ou inglês)...'**
  String get compendiumSearchSpellsHint;

  /// No description provided for @compendiumSearchItemsHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar item (pt-BR ou inglês)...'**
  String get compendiumSearchItemsHint;

  /// No description provided for @compendiumEmptyResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma entrada encontrada com os filtros atuais.'**
  String get compendiumEmptyResults;

  /// No description provided for @compendiumFiltersButton.
  ///
  /// In pt, this message translates to:
  /// **'Filtros'**
  String get compendiumFiltersButton;

  /// No description provided for @compendiumFilterFavoritesOnly.
  ///
  /// In pt, this message translates to:
  /// **'Favoritas'**
  String get compendiumFilterFavoritesOnly;

  /// No description provided for @compendiumFilterCustomOnly.
  ///
  /// In pt, this message translates to:
  /// **'Personalizadas'**
  String get compendiumFilterCustomOnly;

  /// No description provided for @compendiumFilterRitualOnly.
  ///
  /// In pt, this message translates to:
  /// **'Ritual'**
  String get compendiumFilterRitualOnly;

  /// No description provided for @compendiumFilterConcentrationOnly.
  ///
  /// In pt, this message translates to:
  /// **'Concentração'**
  String get compendiumFilterConcentrationOnly;

  /// No description provided for @compendiumFilterAttunementOnly.
  ///
  /// In pt, this message translates to:
  /// **'Requer Sintonização'**
  String get compendiumFilterAttunementOnly;

  /// No description provided for @compendiumFilterCircle.
  ///
  /// In pt, this message translates to:
  /// **'Círculo'**
  String get compendiumFilterCircle;

  /// No description provided for @compendiumFilterSchool.
  ///
  /// In pt, this message translates to:
  /// **'Escola'**
  String get compendiumFilterSchool;

  /// No description provided for @compendiumFilterClass.
  ///
  /// In pt, this message translates to:
  /// **'Classe'**
  String get compendiumFilterClass;

  /// No description provided for @compendiumFilterSource.
  ///
  /// In pt, this message translates to:
  /// **'Fonte'**
  String get compendiumFilterSource;

  /// No description provided for @compendiumFilterCategory.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get compendiumFilterCategory;

  /// No description provided for @compendiumFilterRarity.
  ///
  /// In pt, this message translates to:
  /// **'Raridade'**
  String get compendiumFilterRarity;

  /// No description provided for @compendiumNewSpell.
  ///
  /// In pt, this message translates to:
  /// **'Nova magia'**
  String get compendiumNewSpell;

  /// No description provided for @compendiumNewItem.
  ///
  /// In pt, this message translates to:
  /// **'Novo item'**
  String get compendiumNewItem;

  /// No description provided for @spellCantrip.
  ///
  /// In pt, this message translates to:
  /// **'Truque'**
  String get spellCantrip;

  /// No description provided for @spellCircleLabel.
  ///
  /// In pt, this message translates to:
  /// **'{level}º Círculo'**
  String spellCircleLabel(int level);

  /// No description provided for @spellCastingTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo de conjuração'**
  String get spellCastingTime;

  /// No description provided for @spellRange.
  ///
  /// In pt, this message translates to:
  /// **'Alcance'**
  String get spellRange;

  /// No description provided for @spellComponents.
  ///
  /// In pt, this message translates to:
  /// **'Componentes'**
  String get spellComponents;

  /// No description provided for @spellDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get spellDuration;

  /// No description provided for @spellClasses.
  ///
  /// In pt, this message translates to:
  /// **'Classes'**
  String get spellClasses;

  /// No description provided for @spellHigherLevels.
  ///
  /// In pt, this message translates to:
  /// **'Em Círculos Superiores'**
  String get spellHigherLevels;

  /// No description provided for @spellDuplicateCustom.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar como personalizada'**
  String get spellDuplicateCustom;

  /// No description provided for @spellFavoriteTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Favoritar magia'**
  String get spellFavoriteTooltip;

  /// No description provided for @spellDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir magia personalizada?'**
  String get spellDeleteTitle;

  /// No description provided for @spellDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir \"{name}\"?'**
  String spellDeleteBody(String name);

  /// No description provided for @spellNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Magia não encontrada.'**
  String get spellNotFound;

  /// No description provided for @spellEditorNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova magia personalizada'**
  String get spellEditorNewTitle;

  /// No description provided for @spellEditorEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar magia personalizada'**
  String get spellEditorEditTitle;

  /// No description provided for @spellEditorNamePt.
  ///
  /// In pt, this message translates to:
  /// **'Nome em português'**
  String get spellEditorNamePt;

  /// No description provided for @spellEditorNameEn.
  ///
  /// In pt, this message translates to:
  /// **'Nome em inglês (opcional)'**
  String get spellEditorNameEn;

  /// No description provided for @spellEditorNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da magia.'**
  String get spellEditorNameRequired;

  /// No description provided for @spellEditorLevel.
  ///
  /// In pt, this message translates to:
  /// **'Círculo'**
  String get spellEditorLevel;

  /// No description provided for @spellEditorSchool.
  ///
  /// In pt, this message translates to:
  /// **'Escola'**
  String get spellEditorSchool;

  /// No description provided for @spellEditorCastingAmount.
  ///
  /// In pt, this message translates to:
  /// **'Qtd. tempo'**
  String get spellEditorCastingAmount;

  /// No description provided for @spellEditorCastingUnit.
  ///
  /// In pt, this message translates to:
  /// **'Unidade de conjuração'**
  String get spellEditorCastingUnit;

  /// No description provided for @spellEditorRangeType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de alcance'**
  String get spellEditorRangeType;

  /// No description provided for @spellEditorRangeFeet.
  ///
  /// In pt, this message translates to:
  /// **'Distância (pés, ex.: 60)'**
  String get spellEditorRangeFeet;

  /// No description provided for @spellEditorDurationType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de duração'**
  String get spellEditorDurationType;

  /// No description provided for @spellEditorDurationAmount.
  ///
  /// In pt, this message translates to:
  /// **'Qtd. duração'**
  String get spellEditorDurationAmount;

  /// No description provided for @spellEditorDurationUnit.
  ///
  /// In pt, this message translates to:
  /// **'Unidade de duração'**
  String get spellEditorDurationUnit;

  /// No description provided for @spellEditorMaterial.
  ///
  /// In pt, this message translates to:
  /// **'Componente material (opcional)'**
  String get spellEditorMaterial;

  /// No description provided for @spellEditorDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get spellEditorDescription;

  /// No description provided for @spellEditorDescriptionRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe a descrição da magia.'**
  String get spellEditorDescriptionRequired;

  /// No description provided for @spellEditorHigherLevels.
  ///
  /// In pt, this message translates to:
  /// **'Em Círculos Superiores (opcional)'**
  String get spellEditorHigherLevels;

  /// No description provided for @itemCategoryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get itemCategoryLabel;

  /// No description provided for @itemRarityLabel.
  ///
  /// In pt, this message translates to:
  /// **'Raridade'**
  String get itemRarityLabel;

  /// No description provided for @itemCostLabel.
  ///
  /// In pt, this message translates to:
  /// **'Custo'**
  String get itemCostLabel;

  /// No description provided for @itemWeightLabel.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get itemWeightLabel;

  /// No description provided for @itemAttunementLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sintonização'**
  String get itemAttunementLabel;

  /// No description provided for @itemAttunementRequired.
  ///
  /// In pt, this message translates to:
  /// **'Requer sintonização'**
  String get itemAttunementRequired;

  /// No description provided for @itemWeaponSection.
  ///
  /// In pt, this message translates to:
  /// **'Dados da arma'**
  String get itemWeaponSection;

  /// No description provided for @itemWeaponDamage.
  ///
  /// In pt, this message translates to:
  /// **'Dano'**
  String get itemWeaponDamage;

  /// No description provided for @itemWeaponProperties.
  ///
  /// In pt, this message translates to:
  /// **'Propriedades'**
  String get itemWeaponProperties;

  /// No description provided for @itemWeaponRange.
  ///
  /// In pt, this message translates to:
  /// **'Alcance da arma'**
  String get itemWeaponRange;

  /// No description provided for @itemArmorSection.
  ///
  /// In pt, this message translates to:
  /// **'Dados da armadura'**
  String get itemArmorSection;

  /// No description provided for @itemArmorBaseAc.
  ///
  /// In pt, this message translates to:
  /// **'CA base'**
  String get itemArmorBaseAc;

  /// No description provided for @itemArmorStrengthReq.
  ///
  /// In pt, this message translates to:
  /// **'Força mínima'**
  String get itemArmorStrengthReq;

  /// No description provided for @itemArmorStealthDisadvantage.
  ///
  /// In pt, this message translates to:
  /// **'Desvantagem em Furtividade'**
  String get itemArmorStealthDisadvantage;

  /// No description provided for @itemMagicBonusSection.
  ///
  /// In pt, this message translates to:
  /// **'Bônus mágicos'**
  String get itemMagicBonusSection;

  /// No description provided for @itemDuplicateCustom.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar como personalizado'**
  String get itemDuplicateCustom;

  /// No description provided for @itemFavoriteTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Favoritar item'**
  String get itemFavoriteTooltip;

  /// No description provided for @itemDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir item personalizado?'**
  String get itemDeleteTitle;

  /// No description provided for @itemDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir \"{name}\"?'**
  String itemDeleteBody(String name);

  /// No description provided for @itemNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Item não encontrado.'**
  String get itemNotFound;

  /// No description provided for @itemEditorNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo item personalizado'**
  String get itemEditorNewTitle;

  /// No description provided for @itemEditorEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar item personalizado'**
  String get itemEditorEditTitle;

  /// No description provided for @itemEditorNamePt.
  ///
  /// In pt, this message translates to:
  /// **'Nome em português'**
  String get itemEditorNamePt;

  /// No description provided for @itemEditorNameEn.
  ///
  /// In pt, this message translates to:
  /// **'Nome em inglês (opcional)'**
  String get itemEditorNameEn;

  /// No description provided for @itemEditorNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do item.'**
  String get itemEditorNameRequired;

  /// No description provided for @itemEditorCostGp.
  ///
  /// In pt, this message translates to:
  /// **'Custo em PO (opcional)'**
  String get itemEditorCostGp;

  /// No description provided for @itemEditorWeightLb.
  ///
  /// In pt, this message translates to:
  /// **'Peso em libras (opcional)'**
  String get itemEditorWeightLb;

  /// No description provided for @itemEditorDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get itemEditorDescription;

  /// No description provided for @itemEditorDescriptionRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe a descrição do item.'**
  String get itemEditorDescriptionRequired;

  /// No description provided for @itemEditorDamageDice.
  ///
  /// In pt, this message translates to:
  /// **'Dado de dano (ex.: 1d8)'**
  String get itemEditorDamageDice;

  /// No description provided for @itemEditorDamageType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de dano'**
  String get itemEditorDamageType;

  /// No description provided for @itemEditorBaseAc.
  ///
  /// In pt, this message translates to:
  /// **'CA base (ex.: 14)'**
  String get itemEditorBaseAc;

  /// No description provided for @itemEditorMagicAc.
  ///
  /// In pt, this message translates to:
  /// **'Bônus na CA (opcional)'**
  String get itemEditorMagicAc;

  /// No description provided for @itemEditorMagicAttack.
  ///
  /// In pt, this message translates to:
  /// **'Bônus de ataque (opcional)'**
  String get itemEditorMagicAttack;

  /// No description provided for @itemEditorMagicDamage.
  ///
  /// In pt, this message translates to:
  /// **'Bônus de dano (opcional)'**
  String get itemEditorMagicDamage;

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
  /// **'Versão 0.1.0 (Marco M1 · Conteúdo e Compêndio)'**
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
