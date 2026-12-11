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
  /// **'Offline-first com nuvem opcional'**
  String get onboardingBackupTitle;

  /// No description provided for @onboardingBackupBody.
  ///
  /// In pt, this message translates to:
  /// **'Jogue como convidado no dispositivo ou entre com sua conta para sincronizar fichas, campanhas e memórias no Supabase. Você também pode exportar backups manuais quando quiser.'**
  String get onboardingBackupBody;

  /// No description provided for @onboardingImportOptional.
  ///
  /// In pt, this message translates to:
  /// **'Importar pacote (.brompack.json)'**
  String get onboardingImportOptional;

  /// No description provided for @onboardingContinueAsGuest.
  ///
  /// In pt, this message translates to:
  /// **'Continuar como convidado'**
  String get onboardingContinueAsGuest;

  /// No description provided for @onboardingGuestHint.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados ficam salvos offline neste dispositivo. Você pode entrar ou criar uma conta depois em Configurações.'**
  String get onboardingGuestHint;

  /// No description provided for @onboardingOrDivider.
  ///
  /// In pt, this message translates to:
  /// **'ou'**
  String get onboardingOrDivider;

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

  /// No description provided for @homeRecentCharactersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Personagens recentes'**
  String get homeRecentCharactersTitle;

  /// No description provided for @homeRecentCharactersEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum personagem criado ainda.'**
  String get homeRecentCharactersEmpty;

  /// No description provided for @homeCreateCharacterCta.
  ///
  /// In pt, this message translates to:
  /// **'Criar personagem'**
  String get homeCreateCharacterCta;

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
  /// **'Crie seu primeiro herói seguindo as regras do SRD 5.1.'**
  String get charactersEmptyBody;

  /// No description provided for @charactersNewButton.
  ///
  /// In pt, this message translates to:
  /// **'Novo personagem'**
  String get charactersNewButton;

  /// No description provided for @charactersSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar personagem por nome, raça ou classe...'**
  String get charactersSearchHint;

  /// No description provided for @charactersEmptySearch.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum personagem encontrado para a busca atual.'**
  String get charactersEmptySearch;

  /// No description provided for @charactersLevelBadge.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String charactersLevelBadge(int level);

  /// No description provided for @charactersDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar'**
  String get charactersDuplicate;

  /// No description provided for @charactersDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir personagem?'**
  String get charactersDeleteTitle;

  /// No description provided for @charactersDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir \"{name}\"? Esta ação não pode ser desfeita.'**
  String charactersDeleteBody(String name);

  /// No description provided for @charactersDuplicatedSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Cópia de \"{name}\" criada.'**
  String charactersDuplicatedSnackbar(String name);

  /// No description provided for @builderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo personagem (Nível 1)'**
  String get builderTitle;

  /// No description provided for @builderStepLabel.
  ///
  /// In pt, this message translates to:
  /// **'Passo {current} de {total} · {title}'**
  String builderStepLabel(int current, int total, String title);

  /// No description provided for @builderBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get builderBack;

  /// No description provided for @builderNext.
  ///
  /// In pt, this message translates to:
  /// **'Avançar'**
  String get builderNext;

  /// No description provided for @builderSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar personagem'**
  String get builderSave;

  /// No description provided for @builderStepRace.
  ///
  /// In pt, this message translates to:
  /// **'Raça'**
  String get builderStepRace;

  /// No description provided for @builderStepClass.
  ///
  /// In pt, this message translates to:
  /// **'Classe'**
  String get builderStepClass;

  /// No description provided for @builderStepAbilities.
  ///
  /// In pt, this message translates to:
  /// **'Atributos'**
  String get builderStepAbilities;

  /// No description provided for @builderStepBackground.
  ///
  /// In pt, this message translates to:
  /// **'Antecedente'**
  String get builderStepBackground;

  /// No description provided for @builderStepProficiencies.
  ///
  /// In pt, this message translates to:
  /// **'Proficiências'**
  String get builderStepProficiencies;

  /// No description provided for @builderStepEquipment.
  ///
  /// In pt, this message translates to:
  /// **'Equipamento'**
  String get builderStepEquipment;

  /// No description provided for @builderStepSpells.
  ///
  /// In pt, this message translates to:
  /// **'Magias'**
  String get builderStepSpells;

  /// No description provided for @builderStepDetails.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes'**
  String get builderStepDetails;

  /// No description provided for @builderStepReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get builderStepReview;

  /// No description provided for @builderFreeModeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Modo livre'**
  String get builderFreeModeLabel;

  /// No description provided for @builderFreeModeTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Permite salvar e escolher opções mesmo que ultrapassem limites do SRD 5.1.'**
  String get builderFreeModeTooltip;

  /// No description provided for @builderSpeedFt.
  ///
  /// In pt, this message translates to:
  /// **'{speed} pés'**
  String builderSpeedFt(int speed);

  /// No description provided for @builderDarkvision.
  ///
  /// In pt, this message translates to:
  /// **'Visão no Escuro {ft} pés'**
  String builderDarkvision(int ft);

  /// No description provided for @builderSubraceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sub-raça'**
  String get builderSubraceTitle;

  /// No description provided for @builderTraitsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Traços raciais'**
  String get builderTraitsTitle;

  /// No description provided for @builderDraconicAncestryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ancestralidade Dracônica'**
  String get builderDraconicAncestryTitle;

  /// No description provided for @builderDraconicAncestryHint.
  ///
  /// In pt, this message translates to:
  /// **'Escolha agora a linhagem do dragão (define sua Arma de Sopro e resistência elemental).'**
  String get builderDraconicAncestryHint;

  /// No description provided for @builderHitDie.
  ///
  /// In pt, this message translates to:
  /// **'Dado de Vida: d{die}'**
  String builderHitDie(int die);

  /// No description provided for @builderSavingThrowsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Salvaguardas'**
  String get builderSavingThrowsLabel;

  /// No description provided for @builderSubclassLevel1Title.
  ///
  /// In pt, this message translates to:
  /// **'Subclasse (Nível 1)'**
  String get builderSubclassLevel1Title;

  /// No description provided for @builderSubclassLaterTitle.
  ///
  /// In pt, this message translates to:
  /// **'Subclasse desbloqueada no nível {level}'**
  String builderSubclassLaterTitle(int level);

  /// No description provided for @builderSubclassLaterBody.
  ///
  /// In pt, this message translates to:
  /// **'No SRD 5.1 esta classe escolhe sua subclasse ao avançar ao nível {level}: {subclasses}. Você a selecionará na evolução.'**
  String builderSubclassLaterBody(int level, String subclasses);

  /// No description provided for @builderClassHelpTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Seu Dado de Vida define os Pontos de Vida no 1º nível (máximo do dado + mod. de CON). Algumas classes escolhem sua subclasse já no nível 1.'**
  String get builderClassHelpTooltip;

  /// No description provided for @builderAbilitiesHelpTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Compra de Pontos dá 27 pontos (valores 8 a 15, regra oficial 5e). Conjunto Padrão usa [15, 14, 13, 12, 10, 8]. Rolar 4d6 descarta o menor dado. Com Modo Livre ativado, o modo Manual permite definir valores base até 20.'**
  String get builderAbilitiesHelpTooltip;

  /// No description provided for @builderMethodPointBuy.
  ///
  /// In pt, this message translates to:
  /// **'Compra (27 pts)'**
  String get builderMethodPointBuy;

  /// No description provided for @builderMethodStandardArray.
  ///
  /// In pt, this message translates to:
  /// **'Conjunto Padrão'**
  String get builderMethodStandardArray;

  /// No description provided for @builderMethodRolled.
  ///
  /// In pt, this message translates to:
  /// **'Rolar 4d6'**
  String get builderMethodRolled;

  /// No description provided for @builderMethodManual.
  ///
  /// In pt, this message translates to:
  /// **'Manual'**
  String get builderMethodManual;

  /// No description provided for @builderPointBuyOfficialHint.
  ///
  /// In pt, this message translates to:
  /// **'Pelo SRD 5.1, a compra vai de 8 a 15 antes dos bônus raciais. Ative o Modo Livre acima para definir valores manualmente até 20.'**
  String get builderPointBuyOfficialHint;

  /// No description provided for @builderManualModeHint.
  ///
  /// In pt, this message translates to:
  /// **'Modo Manual ativo: ajuste livremente cada atributo base entre 1 e 20.'**
  String get builderManualModeHint;

  /// No description provided for @builderPointsRemaining.
  ///
  /// In pt, this message translates to:
  /// **'Pontos restantes: {points}'**
  String builderPointsRemaining(int points);

  /// No description provided for @builderRerollAll.
  ///
  /// In pt, this message translates to:
  /// **'Rolar tudo novamente'**
  String get builderRerollAll;

  /// No description provided for @builderRaceAbilityPickTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha +{count} em atributos distintos'**
  String builderRaceAbilityPickTitle(int count);

  /// No description provided for @builderTotalPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get builderTotalPrefix;

  /// No description provided for @builderBackgroundSkills.
  ///
  /// In pt, this message translates to:
  /// **'Perícias concedidas'**
  String get builderBackgroundSkills;

  /// No description provided for @builderBackgroundFeature.
  ///
  /// In pt, this message translates to:
  /// **'Característica do antecedente'**
  String get builderBackgroundFeature;

  /// No description provided for @builderSrdBackgroundBanner.
  ///
  /// In pt, this message translates to:
  /// **'O SRD 5.1 gratuito inclui apenas o antecedente Acólito e a regra de criar um Antecedente Personalizado (2 perícias + 2 idiomas/ferramentas). Outros antecedentes podem ser importados em Fontes.'**
  String get builderSrdBackgroundBanner;

  /// No description provided for @builderCustomBgTitle.
  ///
  /// In pt, this message translates to:
  /// **'Antecedente Personalizado (SRD 5.1)'**
  String get builderCustomBgTitle;

  /// No description provided for @builderCustomBgSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha 2 perícias, 2 idiomas ou ferramentas e um nome para seu antecedente.'**
  String get builderCustomBgSubtitle;

  /// No description provided for @builderCustomBgNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do antecedente personalizado'**
  String get builderCustomBgNameLabel;

  /// No description provided for @builderCustomBgSkillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perícias ({chosen}/2)'**
  String builderCustomBgSkillsTitle(int chosen);

  /// No description provided for @builderCustomBgExtrasTitle.
  ///
  /// In pt, this message translates to:
  /// **'Idiomas e ferramentas ({chosen}/2)'**
  String builderCustomBgExtrasTitle(int chosen);

  /// No description provided for @builderCustomBgFeatureNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da característica (opcional)'**
  String get builderCustomBgFeatureNameLabel;

  /// No description provided for @builderCustomBgFeatureDescLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição da característica (opcional)'**
  String get builderCustomBgFeatureDescLabel;

  /// No description provided for @builderCustomBgDefaultName.
  ///
  /// In pt, this message translates to:
  /// **'Antecedente Personalizado'**
  String get builderCustomBgDefaultName;

  /// No description provided for @builderClassSkillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perícias da classe ({chosen}/{max})'**
  String builderClassSkillsTitle(int chosen, int max);

  /// No description provided for @builderRaceSkillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perícias raciais ({chosen}/{max})'**
  String builderRaceSkillsTitle(int chosen, int max);

  /// No description provided for @builderLanguagesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Idiomas adicionais ({chosen}/{max})'**
  String builderLanguagesTitle(int chosen, int max);

  /// No description provided for @builderToolsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ferramenta ou instrumento ({chosen}/{max})'**
  String builderToolsTitle(int chosen, int max);

  /// No description provided for @builderHighElfCantripTitle.
  ///
  /// In pt, this message translates to:
  /// **'Truque de Alto Elfo (lista de Mago)'**
  String get builderHighElfCantripTitle;

  /// No description provided for @builderEquipModePackage.
  ///
  /// In pt, this message translates to:
  /// **'Pacote inicial da classe'**
  String get builderEquipModePackage;

  /// No description provided for @builderEquipModeGold.
  ///
  /// In pt, this message translates to:
  /// **'Ouro inicial ({gp} PO média)'**
  String builderEquipModeGold(int gp);

  /// No description provided for @builderEquipFixedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Equipamento garantido'**
  String get builderEquipFixedTitle;

  /// No description provided for @builderKitContainsPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Contém:'**
  String get builderKitContainsPrefix;

  /// No description provided for @builderSpellsNotCasterLvl1.
  ///
  /// In pt, this message translates to:
  /// **'Esta classe não conjura magias no 1º nível.'**
  String get builderSpellsNotCasterLvl1;

  /// No description provided for @builderSpellsRuleKnownBanner.
  ///
  /// In pt, this message translates to:
  /// **'Pelas regras do SRD 5.1, {className} no 1º nível conhece {cantrips} truque(s) e {spells} magia(s) de 1º círculo. Ative Modo Livre acima para remover os limites.'**
  String builderSpellsRuleKnownBanner(
    String className,
    int cantrips,
    int spells,
  );

  /// No description provided for @builderSpellsRulePreparedBanner.
  ///
  /// In pt, this message translates to:
  /// **'Pelas regras do SRD 5.1, {className} no 1º nível conhece {cantrips} truque(s) e tem acesso a toda a lista de 1º círculo (prepara até {prepared} por dia após descanso longo).'**
  String builderSpellsRulePreparedBanner(
    String className,
    int cantrips,
    int prepared,
  );

  /// No description provided for @builderSpellsSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar magia na lista...'**
  String get builderSpellsSearchHint;

  /// No description provided for @builderSpellsLimitReached.
  ///
  /// In pt, this message translates to:
  /// **'Limite do 1º nível pelo SRD 5.1 atingido ({limit}). Desmarque outra ou ative Modo Livre.'**
  String builderSpellsLimitReached(int limit);

  /// No description provided for @builderSpellsViewDescription.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver a descrição completa'**
  String get builderSpellsViewDescription;

  /// No description provided for @builderSpellsCantripsSection.
  ///
  /// In pt, this message translates to:
  /// **'Truques ({chosen}/{max})'**
  String builderSpellsCantripsSection(int chosen, int max);

  /// No description provided for @builderSpellsFirstCircleSection.
  ///
  /// In pt, this message translates to:
  /// **'Magias de 1º Círculo'**
  String get builderSpellsFirstCircleSection;

  /// No description provided for @builderSpellsKnownLimit.
  ///
  /// In pt, this message translates to:
  /// **'Escolhidas: {chosen}/{max}'**
  String builderSpellsKnownLimit(int chosen, int max);

  /// No description provided for @builderSpellsPreparedInfo.
  ///
  /// In pt, this message translates to:
  /// **'Classe de preparação: você poderá preparar até {limit} magias após descanso longo.'**
  String builderSpellsPreparedInfo(int limit);

  /// No description provided for @builderAlwaysPreparedTag.
  ///
  /// In pt, this message translates to:
  /// **'Sempre preparada'**
  String get builderAlwaysPreparedTag;

  /// No description provided for @builderNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do personagem'**
  String get builderNameLabel;

  /// No description provided for @builderDefaultHeroName.
  ///
  /// In pt, this message translates to:
  /// **'Herói Sem Nome'**
  String get builderDefaultHeroName;

  /// No description provided for @builderAlignmentLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tendência'**
  String get builderAlignmentLabel;

  /// No description provided for @builderPersonalityLabel.
  ///
  /// In pt, this message translates to:
  /// **'Traços de personalidade'**
  String get builderPersonalityLabel;

  /// No description provided for @builderIdealsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ideais'**
  String get builderIdealsLabel;

  /// No description provided for @builderBondsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Vínculos'**
  String get builderBondsLabel;

  /// No description provided for @builderFlawsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Defeitos'**
  String get builderFlawsLabel;

  /// No description provided for @builderBackstoryLabel.
  ///
  /// In pt, this message translates to:
  /// **'História'**
  String get builderBackstoryLabel;

  /// No description provided for @builderReviewReady.
  ///
  /// In pt, this message translates to:
  /// **'Tudo pronto conforme as regras do SRD 5.1!'**
  String get builderReviewReady;

  /// No description provided for @builderReviewPendingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pendências (você ainda pode salvar)'**
  String get builderReviewPendingTitle;

  /// No description provided for @sheetHpLabel.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de Vida'**
  String get sheetHpLabel;

  /// No description provided for @sheetTempHpLabel.
  ///
  /// In pt, this message translates to:
  /// **'Temp: +{temp}'**
  String sheetTempHpLabel(int temp);

  /// No description provided for @sheetAcLabel.
  ///
  /// In pt, this message translates to:
  /// **'CA'**
  String get sheetAcLabel;

  /// No description provided for @sheetInitiativeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Iniciativa'**
  String get sheetInitiativeLabel;

  /// No description provided for @sheetSpeedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Deslocamento'**
  String get sheetSpeedLabel;

  /// No description provided for @sheetProficiencyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Proficiência'**
  String get sheetProficiencyLabel;

  /// No description provided for @sheetPassivePerceptionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Perc. Passiva'**
  String get sheetPassivePerceptionLabel;

  /// No description provided for @sheetDamageAction.
  ///
  /// In pt, this message translates to:
  /// **'Dano'**
  String get sheetDamageAction;

  /// No description provided for @sheetHealAction.
  ///
  /// In pt, this message translates to:
  /// **'Cura'**
  String get sheetHealAction;

  /// No description provided for @sheetShortRestAction.
  ///
  /// In pt, this message translates to:
  /// **'Descanso Curto'**
  String get sheetShortRestAction;

  /// No description provided for @sheetLongRestAction.
  ///
  /// In pt, this message translates to:
  /// **'Descanso Longo'**
  String get sheetLongRestAction;

  /// No description provided for @sheetShortRestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descanso Curto'**
  String get sheetShortRestTitle;

  /// No description provided for @sheetShortRestBody.
  ///
  /// In pt, this message translates to:
  /// **'Recupera espaços de Pacto e permite gastar Dados de Vida disponíveis.'**
  String get sheetShortRestBody;

  /// No description provided for @sheetSpendHitDieLabel.
  ///
  /// In pt, this message translates to:
  /// **'Gastar 1 Dado de Vida (d{die})'**
  String sheetSpendHitDieLabel(int die);

  /// No description provided for @sheetHitDiceAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Disponíveis: {avail}/{total}'**
  String sheetHitDiceAvailable(int avail, int total);

  /// No description provided for @sheetAmountPrompt.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get sheetAmountPrompt;

  /// No description provided for @sheetLongRestCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Descanso longo concluído: PV e espaços restaurados.'**
  String get sheetLongRestCompleted;

  /// No description provided for @sheetBreakdownTitle.
  ///
  /// In pt, this message translates to:
  /// **'Detalhamento de cálculo'**
  String get sheetBreakdownTitle;

  /// No description provided for @sheetBreakdownTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get sheetBreakdownTotal;

  /// No description provided for @sheetTabCombat.
  ///
  /// In pt, this message translates to:
  /// **'Combate'**
  String get sheetTabCombat;

  /// No description provided for @sheetTabSkills.
  ///
  /// In pt, this message translates to:
  /// **'Perícias'**
  String get sheetTabSkills;

  /// No description provided for @sheetTabSpells.
  ///
  /// In pt, this message translates to:
  /// **'Magias'**
  String get sheetTabSpells;

  /// No description provided for @sheetTabInventory.
  ///
  /// In pt, this message translates to:
  /// **'Inventário'**
  String get sheetTabInventory;

  /// No description provided for @sheetTabDetails.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes'**
  String get sheetTabDetails;

  /// No description provided for @sheetSavingThrowsSection.
  ///
  /// In pt, this message translates to:
  /// **'Salvaguardas'**
  String get sheetSavingThrowsSection;

  /// No description provided for @sheetAttacksSection.
  ///
  /// In pt, this message translates to:
  /// **'Ataques'**
  String get sheetAttacksSection;

  /// No description provided for @sheetFeaturesSection.
  ///
  /// In pt, this message translates to:
  /// **'Características e traços'**
  String get sheetFeaturesSection;

  /// No description provided for @sheetResistancesSection.
  ///
  /// In pt, this message translates to:
  /// **'Resistências'**
  String get sheetResistancesSection;

  /// No description provided for @sheetSensesSection.
  ///
  /// In pt, this message translates to:
  /// **'Sentidos'**
  String get sheetSensesSection;

  /// No description provided for @sheetSkillPassivePrefix.
  ///
  /// In pt, this message translates to:
  /// **'Passiva'**
  String get sheetSkillPassivePrefix;

  /// No description provided for @sheetSpellDcLabel.
  ///
  /// In pt, this message translates to:
  /// **'CD da Magia'**
  String get sheetSpellDcLabel;

  /// No description provided for @sheetSpellAttackLabel.
  ///
  /// In pt, this message translates to:
  /// **'Ataque Mágico'**
  String get sheetSpellAttackLabel;

  /// No description provided for @sheetSpellSlotsSection.
  ///
  /// In pt, this message translates to:
  /// **'Espaços de Magia'**
  String get sheetSpellSlotsSection;

  /// No description provided for @sheetPactSlotsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Magia de Pacto (Círculo {level})'**
  String sheetPactSlotsLabel(int level);

  /// No description provided for @sheetSpellCircleTitle.
  ///
  /// In pt, this message translates to:
  /// **'{circle}º Círculo'**
  String sheetSpellCircleTitle(int circle);

  /// No description provided for @sheetCantripsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Truques'**
  String get sheetCantripsTitle;

  /// No description provided for @sheetNoSpellsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma magia vinculada ainda.'**
  String get sheetNoSpellsYet;

  /// No description provided for @sheetCarryWeightLabel.
  ///
  /// In pt, this message translates to:
  /// **'Carga: {carried} / {capacity}'**
  String sheetCarryWeightLabel(String carried, String capacity);

  /// No description provided for @sheetEncumberedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sobrecarregado'**
  String get sheetEncumberedLabel;

  /// No description provided for @sheetAttunementLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sintonização: {used}/{max}'**
  String sheetAttunementLabel(int used, int max);

  /// No description provided for @sheetEquippedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Equipado'**
  String get sheetEquippedLabel;

  /// No description provided for @sheetAttunedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sintonizado'**
  String get sheetAttunedLabel;

  /// No description provided for @sheetKitItemsCount.
  ///
  /// In pt, this message translates to:
  /// **'Kit com {count} itens internos'**
  String sheetKitItemsCount(int count);

  /// No description provided for @sheetNoItemsYet.
  ///
  /// In pt, this message translates to:
  /// **'Inventário vazio.'**
  String get sheetNoItemsYet;

  /// No description provided for @sheetLanguagesSection.
  ///
  /// In pt, this message translates to:
  /// **'Idiomas'**
  String get sheetLanguagesSection;

  /// No description provided for @sheetProficienciesSection.
  ///
  /// In pt, this message translates to:
  /// **'Proficiências'**
  String get sheetProficienciesSection;

  /// No description provided for @sheetNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Personagem não encontrado.'**
  String get sheetNotFound;

  /// No description provided for @sheetTempHpAction.
  ///
  /// In pt, this message translates to:
  /// **'PV Temp'**
  String get sheetTempHpAction;

  /// No description provided for @sheetInspirationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Inspiração'**
  String get sheetInspirationLabel;

  /// No description provided for @sheetXpLabel.
  ///
  /// In pt, this message translates to:
  /// **'XP: {xp} / {next}'**
  String sheetXpLabel(int xp, String next);

  /// No description provided for @sheetMilestoneLabel.
  ///
  /// In pt, this message translates to:
  /// **'Progressão por Marco'**
  String get sheetMilestoneLabel;

  /// No description provided for @sheetAddXpAction.
  ///
  /// In pt, this message translates to:
  /// **'+XP'**
  String get sheetAddXpAction;

  /// No description provided for @sheetProgressionToggleTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Alternar XP / Marco'**
  String get sheetProgressionToggleTooltip;

  /// No description provided for @sheetLevelUpAction.
  ///
  /// In pt, this message translates to:
  /// **'Subir de nível'**
  String get sheetLevelUpAction;

  /// No description provided for @sheetUndoLevelAction.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer último nível'**
  String get sheetUndoLevelAction;

  /// No description provided for @sheetUndoLevelTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer último nível?'**
  String get sheetUndoLevelTitle;

  /// No description provided for @sheetUndoLevelBody.
  ///
  /// In pt, this message translates to:
  /// **'Isso removerá o nível mais recente, suas melhorias e ajustes de PV.'**
  String get sheetUndoLevelBody;

  /// No description provided for @sheetDeathSavesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Salvaguardas contra Morte'**
  String get sheetDeathSavesTitle;

  /// No description provided for @sheetDeathSuccesses.
  ///
  /// In pt, this message translates to:
  /// **'Sucessos'**
  String get sheetDeathSuccesses;

  /// No description provided for @sheetDeathFailures.
  ///
  /// In pt, this message translates to:
  /// **'Falhas'**
  String get sheetDeathFailures;

  /// No description provided for @sheetResourcesSection.
  ///
  /// In pt, this message translates to:
  /// **'Recursos de classe e raça'**
  String get sheetResourcesSection;

  /// No description provided for @sheetConditionsSection.
  ///
  /// In pt, this message translates to:
  /// **'Condições'**
  String get sheetConditionsSection;

  /// No description provided for @sheetExhaustionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Exaustão: Nível {level}'**
  String sheetExhaustionLabel(int level);

  /// No description provided for @sheetLinkSpellAction.
  ///
  /// In pt, this message translates to:
  /// **'Vincular magia'**
  String get sheetLinkSpellAction;

  /// No description provided for @sheetLinkSpellTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular magia ({className})'**
  String sheetLinkSpellTitle(String className);

  /// No description provided for @sheetPreparedCounter.
  ///
  /// In pt, this message translates to:
  /// **'Preparadas: {used}/{limit}'**
  String sheetPreparedCounter(int used, int limit);

  /// No description provided for @sheetSpellPreparedLabel.
  ///
  /// In pt, this message translates to:
  /// **'Preparada'**
  String get sheetSpellPreparedLabel;

  /// No description provided for @sheetSpellInSpellbookLabel.
  ///
  /// In pt, this message translates to:
  /// **'Grimório'**
  String get sheetSpellInSpellbookLabel;

  /// No description provided for @sheetAddItemAction.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar item'**
  String get sheetAddItemAction;

  /// No description provided for @sheetAddItemTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar item ao inventário'**
  String get sheetAddItemTitle;

  /// No description provided for @sheetEditCurrencyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Moedas'**
  String get sheetEditCurrencyTitle;

  /// No description provided for @sheetConsolidateCoinsAction.
  ///
  /// In pt, this message translates to:
  /// **'Consolidar moedas'**
  String get sheetConsolidateCoinsAction;

  /// No description provided for @sheetItemNotesHint.
  ///
  /// In pt, this message translates to:
  /// **'Nota do item (opcional)'**
  String get sheetItemNotesHint;

  /// No description provided for @sheetEditItemNoteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar nota do item'**
  String get sheetEditItemNoteTitle;

  /// No description provided for @sheetAttunementLimitSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Limite de 3 itens sintonizados atingido (remova um ou ative Modo Livre).'**
  String get sheetAttunementLimitSnackbar;

  /// No description provided for @sheetNotesSection.
  ///
  /// In pt, this message translates to:
  /// **'Notas'**
  String get sheetNotesSection;

  /// No description provided for @sheetNotesSavedSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Notas salvas.'**
  String get sheetNotesSavedSnackbar;

  /// No description provided for @sheetPortraitAction.
  ///
  /// In pt, this message translates to:
  /// **'Alterar retrato'**
  String get sheetPortraitAction;

  /// No description provided for @sheetPortraitClearAction.
  ///
  /// In pt, this message translates to:
  /// **'Remover retrato'**
  String get sheetPortraitClearAction;

  /// No description provided for @diceRollerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rolador de dados'**
  String get diceRollerTitle;

  /// No description provided for @diceModeNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get diceModeNormal;

  /// No description provided for @diceModeAdvantage.
  ///
  /// In pt, this message translates to:
  /// **'Vantagem'**
  String get diceModeAdvantage;

  /// No description provided for @diceModeDisadvantage.
  ///
  /// In pt, this message translates to:
  /// **'Desvantagem'**
  String get diceModeDisadvantage;

  /// No description provided for @diceRollAgain.
  ///
  /// In pt, this message translates to:
  /// **'Rolar novamente'**
  String get diceRollAgain;

  /// No description provided for @diceRollDamage.
  ///
  /// In pt, this message translates to:
  /// **'Rolar dano'**
  String get diceRollDamage;

  /// No description provided for @diceNaturalRoll.
  ///
  /// In pt, this message translates to:
  /// **'Natural'**
  String get diceNaturalRoll;

  /// No description provided for @diceCritLabel.
  ///
  /// In pt, this message translates to:
  /// **'CRÍTICO!'**
  String get diceCritLabel;

  /// No description provided for @diceFumbleLabel.
  ///
  /// In pt, this message translates to:
  /// **'FALHA CRÍTICA'**
  String get diceFumbleLabel;

  /// No description provided for @diceTotalResult.
  ///
  /// In pt, this message translates to:
  /// **'Resultado: {total}'**
  String diceTotalResult(int total);

  /// No description provided for @diceViewBreakdown.
  ///
  /// In pt, this message translates to:
  /// **'Ver cálculo'**
  String get diceViewBreakdown;

  /// No description provided for @diceFreeRollButton.
  ///
  /// In pt, this message translates to:
  /// **'Rolar'**
  String get diceFreeRollButton;

  /// No description provided for @diceCountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get diceCountLabel;

  /// No description provided for @diceModifierLabel.
  ///
  /// In pt, this message translates to:
  /// **'Modificador'**
  String get diceModifierLabel;

  /// No description provided for @levelUpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Subir de nível ({from} → {to})'**
  String levelUpTitle(int from, int to);

  /// No description provided for @levelUpChooseClass.
  ///
  /// In pt, this message translates to:
  /// **'Escolha a classe para este nível'**
  String get levelUpChooseClass;

  /// No description provided for @levelUpClassLevelTag.
  ///
  /// In pt, this message translates to:
  /// **'Vai ao nível {level}'**
  String levelUpClassLevelTag(int level);

  /// No description provided for @levelUpMulticlassPrereqWarning.
  ///
  /// In pt, this message translates to:
  /// **'Pré-requisito de multiclasse não atendido'**
  String get levelUpMulticlassPrereqWarning;

  /// No description provided for @levelUpHpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de Vida do nível'**
  String get levelUpHpTitle;

  /// No description provided for @levelUpHpAverageOption.
  ///
  /// In pt, this message translates to:
  /// **'Média (+{avg})'**
  String levelUpHpAverageOption(int avg);

  /// No description provided for @levelUpHpRollOption.
  ///
  /// In pt, this message translates to:
  /// **'Rolar d{die}'**
  String levelUpHpRollOption(int die);

  /// No description provided for @levelUpRollDieButton.
  ///
  /// In pt, this message translates to:
  /// **'Rolar'**
  String get levelUpRollDieButton;

  /// No description provided for @levelUpSubclassTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha sua Subclasse'**
  String get levelUpSubclassTitle;

  /// No description provided for @levelUpAsiTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aumento no Valor de Atributo (+2 pontos)'**
  String get levelUpAsiTitle;

  /// No description provided for @levelUpMulticlassSkillsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Perícias de multiclasse ({chosen}/{max})'**
  String levelUpMulticlassSkillsTitle(int chosen, int max);

  /// No description provided for @levelUpUnlockedFeaturesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novas características desbloqueadas'**
  String get levelUpUnlockedFeaturesTitle;

  /// No description provided for @levelUpConfirmButton.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar Nível {level}'**
  String levelUpConfirmButton(int level);

  /// No description provided for @compendiumLinkSpellCta.
  ///
  /// In pt, this message translates to:
  /// **'Vincular a um personagem'**
  String get compendiumLinkSpellCta;

  /// No description provided for @compendiumAddToInventoryCta.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ao inventário'**
  String get compendiumAddToInventoryCta;

  /// No description provided for @compendiumNoCharactersHint.
  ///
  /// In pt, this message translates to:
  /// **'Crie um personagem primeiro para vincular.'**
  String get compendiumNoCharactersHint;

  /// No description provided for @compendiumLinkedSpellSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Magia vinculada a {name}.'**
  String compendiumLinkedSpellSnackbar(String name);

  /// No description provided for @compendiumAddedItemSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Item adicionado ao inventário de {name}.'**
  String compendiumAddedItemSnackbar(String name);

  /// No description provided for @compendiumSpellNotEligibleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restrição SRD 5.1'**
  String get compendiumSpellNotEligibleTitle;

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

  /// No description provided for @itemPackContentsSection.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo do kit'**
  String get itemPackContentsSection;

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
  /// **'Crie uma campanha para acompanhar o grupo, o diário de sessões, PNJs e missões ou importe um arquivo .bromcampaign.json.'**
  String get campaignsEmptyBody;

  /// No description provided for @campaignsNewButton.
  ///
  /// In pt, this message translates to:
  /// **'Nova campanha'**
  String get campaignsNewButton;

  /// No description provided for @campaignsImportButton.
  ///
  /// In pt, this message translates to:
  /// **'Importar campanha'**
  String get campaignsImportButton;

  /// No description provided for @campaignsSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar campanha ou mestre...'**
  String get campaignsSearchHint;

  /// No description provided for @campaignsEmptySearch.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma campanha encontrada com este filtro.'**
  String get campaignsEmptySearch;

  /// No description provided for @campaignsFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get campaignsFilterAll;

  /// No description provided for @campaignsFilterActive.
  ///
  /// In pt, this message translates to:
  /// **'Ativas'**
  String get campaignsFilterActive;

  /// No description provided for @campaignsFilterPaused.
  ///
  /// In pt, this message translates to:
  /// **'Pausadas'**
  String get campaignsFilterPaused;

  /// No description provided for @campaignsFilterCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Concluídas'**
  String get campaignsFilterCompleted;

  /// No description provided for @campaignsGmPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Mestre: {name}'**
  String campaignsGmPrefix(String name);

  /// No description provided for @campaignsGmBrom.
  ///
  /// In pt, this message translates to:
  /// **'Mestre: Brom (IA)'**
  String get campaignsGmBrom;

  /// No description provided for @campaignsPartyCount.
  ///
  /// In pt, this message translates to:
  /// **'{local} jogável(is) · {ref} de referência'**
  String campaignsPartyCount(int local, int ref);

  /// No description provided for @campaignsDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir campanha?'**
  String get campaignsDeleteTitle;

  /// No description provided for @campaignsDeleteBody.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que deseja excluir \"{name}\"? O diário e registros da campanha também serão removidos.'**
  String campaignsDeleteBody(String name);

  /// No description provided for @campaignEditorNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova campanha'**
  String get campaignEditorNewTitle;

  /// No description provided for @campaignEditorEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar campanha'**
  String get campaignEditorEditTitle;

  /// No description provided for @campaignEditorNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da campanha'**
  String get campaignEditorNameLabel;

  /// No description provided for @campaignEditorNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da campanha.'**
  String get campaignEditorNameRequired;

  /// No description provided for @campaignEditorSynopsisLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sinopse / premissa'**
  String get campaignEditorSynopsisLabel;

  /// No description provided for @campaignEditorGmIsBromLabel.
  ///
  /// In pt, this message translates to:
  /// **'Brom será o Mestre'**
  String get campaignEditorGmIsBromLabel;

  /// No description provided for @campaignEditorGmNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Mestre'**
  String get campaignEditorGmNameLabel;

  /// No description provided for @campaignEditorStatusLabel.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get campaignEditorStatusLabel;

  /// No description provided for @campaignEditorSourcesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Fontes usadas'**
  String get campaignEditorSourcesLabel;

  /// No description provided for @campaignEditorCoverLabel.
  ///
  /// In pt, this message translates to:
  /// **'Imagem de capa (opcional)'**
  String get campaignEditorCoverLabel;

  /// No description provided for @campaignEditorPickCover.
  ///
  /// In pt, this message translates to:
  /// **'Escolher imagem'**
  String get campaignEditorPickCover;

  /// No description provided for @campaignEditorRemoveCover.
  ///
  /// In pt, this message translates to:
  /// **'Remover capa'**
  String get campaignEditorRemoveCover;

  /// No description provided for @campaignDetailNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Campanha não encontrada.'**
  String get campaignDetailNotFound;

  /// No description provided for @campaignTabParty.
  ///
  /// In pt, this message translates to:
  /// **'Grupo'**
  String get campaignTabParty;

  /// No description provided for @campaignTabDiary.
  ///
  /// In pt, this message translates to:
  /// **'Diário'**
  String get campaignTabDiary;

  /// No description provided for @campaignTabNotes.
  ///
  /// In pt, this message translates to:
  /// **'Registros'**
  String get campaignTabNotes;

  /// No description provided for @campaignLinkedCharsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Personagens vinculados'**
  String get campaignLinkedCharsTitle;

  /// No description provided for @campaignLinkedCharsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum personagem local vinculado ainda.'**
  String get campaignLinkedCharsEmpty;

  /// No description provided for @campaignLinkCharAction.
  ///
  /// In pt, this message translates to:
  /// **'Vincular personagem'**
  String get campaignLinkCharAction;

  /// No description provided for @campaignLinkCharNoneAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Todos os personagens locais já estão vinculados ou não há fichas criadas.'**
  String get campaignLinkCharNoneAvailable;

  /// No description provided for @campaignRefCharsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Personagens de referência (somente leitura)'**
  String get campaignRefCharsTitle;

  /// No description provided for @campaignRefCharsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Importe fichas (.bromchar.json) dos colegas de mesa para consultar aqui.'**
  String get campaignRefCharsEmpty;

  /// No description provided for @campaignImportRefAction.
  ///
  /// In pt, this message translates to:
  /// **'Importar ficha de referência'**
  String get campaignImportRefAction;

  /// No description provided for @campaignRefReadOnlyBanner.
  ///
  /// In pt, this message translates to:
  /// **'Cópia de referência (somente leitura)'**
  String get campaignRefReadOnlyBanner;

  /// No description provided for @campaignRefSaveCopyAction.
  ///
  /// In pt, this message translates to:
  /// **'Salvar cópia editável'**
  String get campaignRefSaveCopyAction;

  /// No description provided for @campaignRefCopySaved.
  ///
  /// In pt, this message translates to:
  /// **'Cópia editável salva em Meus Personagens.'**
  String get campaignRefCopySaved;

  /// No description provided for @campaignSessionsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma sessão registrada ainda.'**
  String get campaignSessionsEmpty;

  /// No description provided for @campaignNewSessionAction.
  ///
  /// In pt, this message translates to:
  /// **'Nova sessão'**
  String get campaignNewSessionAction;

  /// No description provided for @campaignEditSessionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar sessão'**
  String get campaignEditSessionTitle;

  /// No description provided for @campaignSessionNumberLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sessão nº'**
  String get campaignSessionNumberLabel;

  /// No description provided for @campaignSessionDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get campaignSessionDateLabel;

  /// No description provided for @campaignSessionTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título da sessão'**
  String get campaignSessionTitleLabel;

  /// No description provided for @campaignSessionTitleRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título da sessão.'**
  String get campaignSessionTitleRequired;

  /// No description provided for @campaignSessionSummaryLabel.
  ///
  /// In pt, this message translates to:
  /// **'Resumo (suporta Markdown)'**
  String get campaignSessionSummaryLabel;

  /// No description provided for @campaignSessionXpLabel.
  ///
  /// In pt, this message translates to:
  /// **'XP concedido'**
  String get campaignSessionXpLabel;

  /// No description provided for @campaignSessionAddLoot.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar item ao tesouro'**
  String get campaignSessionAddLoot;

  /// No description provided for @campaignSessionCustomLootHint.
  ///
  /// In pt, this message translates to:
  /// **'Ou descreva item livre'**
  String get campaignSessionCustomLootHint;

  /// No description provided for @campaignSessionRewardsApplied.
  ///
  /// In pt, this message translates to:
  /// **'Recompensas aplicadas'**
  String get campaignSessionRewardsApplied;

  /// No description provided for @campaignSessionApplyRewardsAction.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar XP/tesouro'**
  String get campaignSessionApplyRewardsAction;

  /// No description provided for @campaignSessionApplyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar recompensas aos personagens'**
  String get campaignSessionApplyTitle;

  /// No description provided for @campaignSessionSplitCurrencyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Dividir moedas igualmente entre os selecionados'**
  String get campaignSessionSplitCurrencyLabel;

  /// No description provided for @campaignSessionApplyNoTargets.
  ///
  /// In pt, this message translates to:
  /// **'Vincule ao menos um personagem local à campanha para aplicar recompensas.'**
  String get campaignSessionApplyNoTargets;

  /// No description provided for @campaignSessionAppliedSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Recompensas aplicadas a {count} personagem(ns).'**
  String campaignSessionAppliedSnackbar(int count);

  /// No description provided for @campaignNotesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum registro nesta categoria.'**
  String get campaignNotesEmpty;

  /// No description provided for @campaignNewNoteAction.
  ///
  /// In pt, this message translates to:
  /// **'Novo registro'**
  String get campaignNewNoteAction;

  /// No description provided for @campaignEditNoteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar registro'**
  String get campaignEditNoteTitle;

  /// No description provided for @campaignNoteKindLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get campaignNoteKindLabel;

  /// No description provided for @campaignNoteTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título / Nome'**
  String get campaignNoteTitleLabel;

  /// No description provided for @campaignNoteTitleRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o título do registro.'**
  String get campaignNoteTitleRequired;

  /// No description provided for @campaignNoteBodyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição / notas'**
  String get campaignNoteBodyLabel;

  /// No description provided for @campaignNoteTagsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Marcadores (separados por vírgula)'**
  String get campaignNoteTagsLabel;

  /// No description provided for @campaignNoteQuestStatusLabel.
  ///
  /// In pt, this message translates to:
  /// **'Estado da missão'**
  String get campaignNoteQuestStatusLabel;

  /// No description provided for @campaignExportAction.
  ///
  /// In pt, this message translates to:
  /// **'Exportar (.bromcampaign.json)'**
  String get campaignExportAction;

  /// No description provided for @campaignImportErrorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao importar campanha'**
  String get campaignImportErrorTitle;

  /// No description provided for @campaignImportConflictTitle.
  ///
  /// In pt, this message translates to:
  /// **'Campanha já existe'**
  String get campaignImportConflictTitle;

  /// No description provided for @campaignImportConflictBody.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma campanha local com o identificador de \"{name}\".'**
  String campaignImportConflictBody(String name);

  /// No description provided for @campaignImportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Campanha \"{name}\" importada.'**
  String campaignImportSuccess(String name);

  /// No description provided for @homeActiveCampaignsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Campanhas ativas'**
  String get homeActiveCampaignsTitle;

  /// No description provided for @homeActiveCampaignsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma campanha ativa'**
  String get homeActiveCampaignsEmpty;

  /// No description provided for @homeCreateCampaignCta.
  ///
  /// In pt, this message translates to:
  /// **'Criar campanha'**
  String get homeCreateCampaignCta;

  /// No description provided for @homeContinueBromTitle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com o Brom'**
  String get homeContinueBromTitle;

  /// No description provided for @homeContinueBromSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a mesa do Mestre IA e iniciar uma aventura.'**
  String get homeContinueBromSubtitle;

  /// No description provided for @homeContinueBromActiveSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Retomar \"{title}\"'**
  String homeContinueBromActiveSubtitle(String title);

  /// No description provided for @bromTitle.
  ///
  /// In pt, this message translates to:
  /// **'Brom · Mestre e Conselheiro'**
  String get bromTitle;

  /// No description provided for @bromQuote.
  ///
  /// In pt, this message translates to:
  /// **'\"Puxe uma cadeira, viajante. A lareira ainda tem brasas, e eu ainda tenho histórias.\"'**
  String get bromQuote;

  /// No description provided for @bromSetupHint.
  ///
  /// In pt, this message translates to:
  /// **'Converse com o Brom para tirar dúvidas do SRD 5.1, receber dicas para sua ficha ou analisar rotas de avanço e sinergia da campanha.'**
  String get bromSetupHint;

  /// No description provided for @bromConfigureAiAction.
  ///
  /// In pt, this message translates to:
  /// **'Configurar chaves de IA'**
  String get bromConfigureAiAction;

  /// No description provided for @bromActiveProviderLabel.
  ///
  /// In pt, this message translates to:
  /// **'Provedor ativo: {provider} · {model}'**
  String bromActiveProviderLabel(String provider, String model);

  /// No description provided for @bromNoKeyBanner.
  ///
  /// In pt, this message translates to:
  /// **'Configure sua chave gratuita (Groq, Hugging Face ou Anthropic) para conversar com o Brom.'**
  String get bromNoKeyBanner;

  /// No description provided for @bromAdvisorSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conselheiro da Mesa'**
  String get bromAdvisorSectionTitle;

  /// No description provided for @bromAdvisorNewButton.
  ///
  /// In pt, this message translates to:
  /// **'Nova consulta'**
  String get bromAdvisorNewButton;

  /// No description provided for @bromAdvisorEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma consulta salva ainda. Comece uma conversa sobre sua ficha, campanha ou regras do SRD 5.1.'**
  String get bromAdvisorEmpty;

  /// No description provided for @bromOneShotSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aventuras One-shot'**
  String get bromOneShotSectionTitle;

  /// No description provided for @bromOneShotNewButton.
  ///
  /// In pt, this message translates to:
  /// **'Nova One-shot'**
  String get bromOneShotNewButton;

  /// No description provided for @bromCampaignNewButton.
  ///
  /// In pt, this message translates to:
  /// **'Nova Campanha'**
  String get bromCampaignNewButton;

  /// No description provided for @bromModeOneShot.
  ///
  /// In pt, this message translates to:
  /// **'One-shot'**
  String get bromModeOneShot;

  /// No description provided for @bromModeCampaign.
  ///
  /// In pt, this message translates to:
  /// **'Campanha com Brom'**
  String get bromModeCampaign;

  /// No description provided for @bromCampaignSessionBadge.
  ///
  /// In pt, this message translates to:
  /// **'Campanha · Sessão {number}'**
  String bromCampaignSessionBadge(int number);

  /// No description provided for @bromCampaignSessionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sessão {number}'**
  String bromCampaignSessionTitle(int number);

  /// No description provided for @bromEndSessionAction.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar Sessão {number}'**
  String bromEndSessionAction(int number);

  /// No description provided for @bromEndSessionConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Gerar a crônica no diário da campanha, consolidar memórias e pausar entre sessões?'**
  String get bromEndSessionConfirmBody;

  /// No description provided for @bromIntermissionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Intermissão · Sessão {number} concluída'**
  String bromIntermissionTitle(int number);

  /// No description provided for @bromStartNextSessionButton.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar Sessão {number}'**
  String bromStartNextSessionButton(int number);

  /// No description provided for @bromLevelUpBetweenSessions.
  ///
  /// In pt, this message translates to:
  /// **'Subir de nível'**
  String get bromLevelUpBetweenSessions;

  /// No description provided for @bromOpenMemoryAction.
  ///
  /// In pt, this message translates to:
  /// **'Memória do Brom'**
  String get bromOpenMemoryAction;

  /// No description provided for @bromOpenCampaignAction.
  ///
  /// In pt, this message translates to:
  /// **'Abrir campanha'**
  String get bromOpenCampaignAction;

  /// No description provided for @bromOpenBromTableAction.
  ///
  /// In pt, this message translates to:
  /// **'Abrir Mesa do Brom'**
  String get bromOpenBromTableAction;

  /// No description provided for @bromMemoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Memória do Brom'**
  String get bromMemoryTitle;

  /// No description provided for @bromMemoryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma memória registrada ainda. Ao encerrar sessões ou usar ferramentas de registro, fatos aparecerão aqui.'**
  String get bromMemoryEmpty;

  /// No description provided for @bromMemoryEditedBadge.
  ///
  /// In pt, this message translates to:
  /// **'Editado por você'**
  String get bromMemoryEditedBadge;

  /// No description provided for @bromMemoryAddButton.
  ///
  /// In pt, this message translates to:
  /// **'Nova memória'**
  String get bromMemoryAddButton;

  /// No description provided for @bromMemoryEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Editar memória'**
  String get bromMemoryEditTitle;

  /// No description provided for @bromMemoryKindLabel.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get bromMemoryKindLabel;

  /// No description provided for @bromMemoryTitleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get bromMemoryTitleLabel;

  /// No description provided for @bromMemoryBodyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descrição / fato consolidado'**
  String get bromMemoryBodyLabel;

  /// No description provided for @bromMemoryKeywordsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Palavras-chave (separadas por vírgula)'**
  String get bromMemoryKeywordsLabel;

  /// No description provided for @bromMemoryFilterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get bromMemoryFilterAll;

  /// No description provided for @campaignTabMemory.
  ///
  /// In pt, this message translates to:
  /// **'Memória'**
  String get campaignTabMemory;

  /// No description provided for @bromOneShotEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma aventura one-shot iniciada ainda. Escolha um personagem e faça uma Sessão Zero rápida.'**
  String get bromOneShotEmpty;

  /// No description provided for @bromOneShotActiveBadge.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get bromOneShotActiveBadge;

  /// No description provided for @bromOneShotCompletedBadge.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get bromOneShotCompletedBadge;

  /// No description provided for @bromOneShotTurnsLabel.
  ///
  /// In pt, this message translates to:
  /// **'{turns} turno(s)'**
  String bromOneShotTurnsLabel(int turns);

  /// No description provided for @bromSessionZeroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sessão Zero · One-shot'**
  String get bromSessionZeroTitle;

  /// No description provided for @bromSessionZeroCharLabel.
  ///
  /// In pt, this message translates to:
  /// **'Personagem'**
  String get bromSessionZeroCharLabel;

  /// No description provided for @bromSessionZeroNoCharsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum personagem salvo'**
  String get bromSessionZeroNoCharsTitle;

  /// No description provided for @bromSessionZeroNoCharsBody.
  ///
  /// In pt, this message translates to:
  /// **'Crie ou importe um personagem antes de iniciar uma one-shot com o Brom.'**
  String get bromSessionZeroNoCharsBody;

  /// No description provided for @bromSessionZeroCreateCharAction.
  ///
  /// In pt, this message translates to:
  /// **'Criar personagem'**
  String get bromSessionZeroCreateCharAction;

  /// No description provided for @bromSessionZeroCompanionToggle.
  ///
  /// In pt, this message translates to:
  /// **'Incluir companheiro PNJ ({name})'**
  String bromSessionZeroCompanionToggle(String name);

  /// No description provided for @bromSessionZeroCompanionRecommended.
  ///
  /// In pt, this message translates to:
  /// **'Recomendado para aventuras solo de nível 1–2.'**
  String get bromSessionZeroCompanionRecommended;

  /// No description provided for @bromSessionZeroToneLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tom da aventura'**
  String get bromSessionZeroToneLabel;

  /// No description provided for @bromSessionZeroDurationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Duração estimada'**
  String get bromSessionZeroDurationLabel;

  /// No description provided for @bromSessionZeroThemeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tema ou gancho opcional'**
  String get bromSessionZeroThemeLabel;

  /// No description provided for @bromSessionZeroThemeHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: resgate em ruínas submersas, mistério na estalagem...'**
  String get bromSessionZeroThemeHint;

  /// No description provided for @bromSessionZeroLinesLabel.
  ///
  /// In pt, this message translates to:
  /// **'Linhas (proibições absolutas)'**
  String get bromSessionZeroLinesLabel;

  /// No description provided for @bromSessionZeroVeilsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Véus (tratar fora de cena)'**
  String get bromSessionZeroVeilsLabel;

  /// No description provided for @bromSessionZeroCustomSafetyHint.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar tema...'**
  String get bromSessionZeroCustomSafetyHint;

  /// No description provided for @bromSessionZeroShowDcToggle.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar CD dos testes'**
  String get bromSessionZeroShowDcToggle;

  /// No description provided for @bromSessionZeroShowDcHint.
  ///
  /// In pt, this message translates to:
  /// **'Desative para manter a dificuldade oculta até o resultado.'**
  String get bromSessionZeroShowDcHint;

  /// No description provided for @bromSessionZeroStartButton.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar aventura'**
  String get bromSessionZeroStartButton;

  /// No description provided for @bromSessionZeroPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Brom está tecendo o roteiro oculto...'**
  String get bromSessionZeroPreparing;

  /// No description provided for @bromSessionZeroMissingKeyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chave de IA necessária'**
  String get bromSessionZeroMissingKeyTitle;

  /// No description provided for @bromSessionZeroMissingKeyBody.
  ///
  /// In pt, this message translates to:
  /// **'Configure uma chave (Groq, Hugging Face ou Anthropic) em Configurações para jogar com o Brom.'**
  String get bromSessionZeroMissingKeyBody;

  /// No description provided for @bromTableHpPill.
  ///
  /// In pt, this message translates to:
  /// **'PV {current}/{max}'**
  String bromTableHpPill(int current, int max);

  /// No description provided for @bromTableQuickSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Resumo rápido da ficha'**
  String get bromTableQuickSheetTitle;

  /// No description provided for @bromTableOpenFullSheet.
  ///
  /// In pt, this message translates to:
  /// **'Abrir ficha completa'**
  String get bromTableOpenFullSheet;

  /// No description provided for @bromTableCombatRound.
  ///
  /// In pt, this message translates to:
  /// **'Combate · Rodada {round}'**
  String bromTableCombatRound(int round);

  /// No description provided for @bromTableNextTurnAction.
  ///
  /// In pt, this message translates to:
  /// **'Próximo turno'**
  String get bromTableNextTurnAction;

  /// No description provided for @bromTableEndCombatAction.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar combate'**
  String get bromTableEndCombatAction;

  /// No description provided for @bromTablePendingRollBanner.
  ///
  /// In pt, this message translates to:
  /// **'Brom pediu um teste ({reason}). Toque para rolar.'**
  String bromTablePendingRollBanner(String reason);

  /// No description provided for @bromTableRollNowButton.
  ///
  /// In pt, this message translates to:
  /// **'Rolar agora'**
  String get bromTableRollNowButton;

  /// No description provided for @bromTableRollAppTab.
  ///
  /// In pt, this message translates to:
  /// **'Rolar no app'**
  String get bromTableRollAppTab;

  /// No description provided for @bromTableRollPhysicalTab.
  ///
  /// In pt, this message translates to:
  /// **'Dado físico'**
  String get bromTableRollPhysicalTab;

  /// No description provided for @bromTableRollPhysicalLabel.
  ///
  /// In pt, this message translates to:
  /// **'Resultado natural do d20 (1–20)'**
  String get bromTableRollPhysicalLabel;

  /// No description provided for @bromTableRollSubmitButton.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar rolagem'**
  String get bromTableRollSubmitButton;

  /// No description provided for @bromTableRollAgainButton.
  ///
  /// In pt, this message translates to:
  /// **'Rolar d20'**
  String get bromTableRollAgainButton;

  /// No description provided for @bromTableHiddenDcLabel.
  ///
  /// In pt, this message translates to:
  /// **'CD oculta'**
  String get bromTableHiddenDcLabel;

  /// No description provided for @bromTableShownDcLabel.
  ///
  /// In pt, this message translates to:
  /// **'CD {dc}'**
  String bromTableShownDcLabel(int dc);

  /// No description provided for @bromTableUndoAction.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get bromTableUndoAction;

  /// No description provided for @bromTableUndoneTag.
  ///
  /// In pt, this message translates to:
  /// **'Desfeito'**
  String get bromTableUndoneTag;

  /// No description provided for @bromTableUndoDoneSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Último evento desfeito na ficha.'**
  String get bromTableUndoDoneSnackbar;

  /// No description provided for @bromTableXCardTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Carta X (segurança de mesa)'**
  String get bromTableXCardTooltip;

  /// No description provided for @bromTableXCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acionar Carta X?'**
  String get bromTableXCardTitle;

  /// No description provided for @bromTableXCardBody.
  ///
  /// In pt, this message translates to:
  /// **'O Brom interromperá imediatamente esta cena sem questionar e mudará para um caminho seguro.'**
  String get bromTableXCardBody;

  /// No description provided for @bromTableXCardTopicLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tema ou elemento a evitar (opcional)'**
  String get bromTableXCardTopicLabel;

  /// No description provided for @bromTableXCardConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Redirecionar cena'**
  String get bromTableXCardConfirm;

  /// No description provided for @bromTableInputHint.
  ///
  /// In pt, this message translates to:
  /// **'O que você faz?'**
  String get bromTableInputHint;

  /// No description provided for @bromTableFinishAdventure.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar aventura'**
  String get bromTableFinishAdventure;

  /// No description provided for @bromTableFinishConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Gerar o resumo final e marcar esta one-shot como concluída?'**
  String get bromTableFinishConfirmBody;

  /// No description provided for @bromTableExportMarkdown.
  ///
  /// In pt, this message translates to:
  /// **'Exportar crônica (.md)'**
  String get bromTableExportMarkdown;

  /// No description provided for @bromTableExportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Crônica \"{filename}\" pronta.'**
  String bromTableExportSuccess(String filename);

  /// No description provided for @bromTableClosingSummaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Crônica Final da Aventura'**
  String get bromTableClosingSummaryTitle;

  /// No description provided for @bromTableToggleShowDc.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar CD dos testes'**
  String get bromTableToggleShowDc;

  /// No description provided for @bromTableHideDc.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar CD dos testes'**
  String get bromTableHideDc;

  /// No description provided for @bromOneShotSoonTitle.
  ///
  /// In pt, this message translates to:
  /// **'One-shot Solo com o Brom (em breve no M6B)'**
  String get bromOneShotSoonTitle;

  /// No description provided for @bromOneShotSoonBody.
  ///
  /// In pt, this message translates to:
  /// **'Aventuras completas com Sessão Zero, roteiro oculto, rolagens honestas, combate em teatro da mente e Carta X entram na próxima etapa.'**
  String get bromOneShotSoonBody;

  /// No description provided for @bromAdvisorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Brom · Conselheiro'**
  String get bromAdvisorTitle;

  /// No description provided for @bromAdvisorNewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova consulta'**
  String get bromAdvisorNewTitle;

  /// No description provided for @bromAdvisorAskShortcut.
  ///
  /// In pt, this message translates to:
  /// **'Pedir dica ao Brom'**
  String get bromAdvisorAskShortcut;

  /// No description provided for @bromAdvisorCharacterLabel.
  ///
  /// In pt, this message translates to:
  /// **'Personagem'**
  String get bromAdvisorCharacterLabel;

  /// No description provided for @bromAdvisorCampaignLabel.
  ///
  /// In pt, this message translates to:
  /// **'Campanha'**
  String get bromAdvisorCampaignLabel;

  /// No description provided for @bromAdvisorNoneSelected.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum'**
  String get bromAdvisorNoneSelected;

  /// No description provided for @bromAdvisorReadOnlyNotice.
  ///
  /// In pt, this message translates to:
  /// **'Modo somente leitura: o Brom consulta o SRD, sua ficha e a campanha sem alterar dados.'**
  String get bromAdvisorReadOnlyNotice;

  /// No description provided for @bromAdvisorInputHint.
  ///
  /// In pt, this message translates to:
  /// **'Pergunte sobre táticas, magias, multiclasse ou regras...'**
  String get bromAdvisorInputHint;

  /// No description provided for @bromAdvisorConsultingTool.
  ///
  /// In pt, this message translates to:
  /// **'Consultando: {tool}...'**
  String bromAdvisorConsultingTool(String tool);

  /// No description provided for @bromAdvisorToolsUsedPrefix.
  ///
  /// In pt, this message translates to:
  /// **'Fontes consultadas'**
  String get bromAdvisorToolsUsedPrefix;

  /// No description provided for @bromAdvisorTokensLabel.
  ///
  /// In pt, this message translates to:
  /// **'{tokens} tokens'**
  String bromAdvisorTokensLabel(int tokens);

  /// No description provided for @bromAdvisorTokenLimitWarning.
  ///
  /// In pt, this message translates to:
  /// **'Sessão longa: próximo do limite confortável de planos gratuitos. Considere abrir uma nova consulta.'**
  String get bromAdvisorTokenLimitWarning;

  /// No description provided for @bromAdvisorOpenSettingsAction.
  ///
  /// In pt, this message translates to:
  /// **'Abrir chaves de IA'**
  String get bromAdvisorOpenSettingsAction;

  /// No description provided for @bromAdvisorStarterTactics.
  ///
  /// In pt, this message translates to:
  /// **'Qual a melhor tática em combate para este personagem?'**
  String get bromAdvisorStarterTactics;

  /// No description provided for @bromAdvisorStarterProgression.
  ///
  /// In pt, this message translates to:
  /// **'Compare rotas de avanço ou multiclasse para os próximos níveis.'**
  String get bromAdvisorStarterProgression;

  /// No description provided for @bromAdvisorStarterParty.
  ///
  /// In pt, this message translates to:
  /// **'Analise a sinergia e lacunas do grupo desta campanha.'**
  String get bromAdvisorStarterParty;

  /// No description provided for @bromAdvisorStarterSrd.
  ///
  /// In pt, this message translates to:
  /// **'Quais magias ou itens do SRD 5.1 combinam com meu estilo de jogo?'**
  String get bromAdvisorStarterSrd;

  /// No description provided for @settingsAiTile.
  ///
  /// In pt, this message translates to:
  /// **'Chaves e modelos de IA (Brom)'**
  String get settingsAiTile;

  /// No description provided for @settingsAiTileSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Groq, Hugging Face, Anthropic · BYOK'**
  String get settingsAiTileSubtitle;

  /// No description provided for @aiSettingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chaves e Modelos de IA'**
  String get aiSettingsTitle;

  /// No description provided for @aiSettingsProviderLabel.
  ///
  /// In pt, this message translates to:
  /// **'Provedor padrão'**
  String get aiSettingsProviderLabel;

  /// No description provided for @aiSettingsKeySavedMask.
  ///
  /// In pt, this message translates to:
  /// **'Chave salva: {masked}'**
  String aiSettingsKeySavedMask(String masked);

  /// No description provided for @aiSettingsKeyMissing.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma chave configurada para este provedor.'**
  String get aiSettingsKeyMissing;

  /// No description provided for @aiSettingsKeyFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Chave de API'**
  String get aiSettingsKeyFieldLabel;

  /// No description provided for @aiSettingsKeySaveAction.
  ///
  /// In pt, this message translates to:
  /// **'Salvar chave'**
  String get aiSettingsKeySaveAction;

  /// No description provided for @aiSettingsKeySavedSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Chave salva em armazenamento seguro.'**
  String get aiSettingsKeySavedSnackbar;

  /// No description provided for @aiSettingsKeyDeletedSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Chave removida.'**
  String get aiSettingsKeyDeletedSnackbar;

  /// No description provided for @aiSettingsModelLabel.
  ///
  /// In pt, this message translates to:
  /// **'Modelo recomendado'**
  String get aiSettingsModelLabel;

  /// No description provided for @aiSettingsCustomModelLabel.
  ///
  /// In pt, this message translates to:
  /// **'ID personalizado do modelo'**
  String get aiSettingsCustomModelLabel;

  /// No description provided for @aiSettingsNativeToolsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Usar tool calling nativo (desative se o modelo falhar nas consultas)'**
  String get aiSettingsNativeToolsLabel;

  /// No description provided for @aiSettingsTestConnection.
  ///
  /// In pt, this message translates to:
  /// **'Testar conexão'**
  String get aiSettingsTestConnection;

  /// No description provided for @aiSettingsWebWarning.
  ///
  /// In pt, this message translates to:
  /// **'No navegador (Web), a chave é cifrada com WebCrypto e guardada localmente no armazenamento do navegador; evite usar em computadores públicos.'**
  String get aiSettingsWebWarning;

  /// No description provided for @aiSettingsGuideTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como gerar uma chave gratuita'**
  String get aiSettingsGuideTitle;

  /// No description provided for @aiSettingsGuideGroq.
  ///
  /// In pt, this message translates to:
  /// **'1. Acesse console.groq.com/keys\n2. Crie uma conta gratuita e clique em Create API Key.\n3. Cole a chave aqui (começa com gsk_). Planos gratuitos oferecem cota diária generosa para Llama e Qwen.'**
  String get aiSettingsGuideGroq;

  /// No description provided for @aiSettingsGuideHf.
  ///
  /// In pt, this message translates to:
  /// **'1. Acesse huggingface.co/settings/tokens\n2. Gere um token Fine-grained com permissão de \"Make calls to Inference Providers\".\n3. Cole o token aqui (começa com hf_).'**
  String get aiSettingsGuideHf;

  /// No description provided for @aiSettingsGuideAnthropic.
  ///
  /// In pt, this message translates to:
  /// **'1. Acesse console.anthropic.com/settings/keys\n2. Crie uma chave de API (começa com sk-ant-).\n3. Exige créditos pré-pagos na conta Anthropic.'**
  String get aiSettingsGuideAnthropic;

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

  /// No description provided for @settingsBackupSection.
  ///
  /// In pt, this message translates to:
  /// **'Backup e restauração'**
  String get settingsBackupSection;

  /// No description provided for @settingsBackupExport.
  ///
  /// In pt, this message translates to:
  /// **'Exportar backup completo (.brombackup.json)'**
  String get settingsBackupExport;

  /// No description provided for @settingsBackupRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar backup'**
  String get settingsBackupRestore;

  /// No description provided for @settingsBackupNever.
  ///
  /// In pt, this message translates to:
  /// **'Último backup: nunca realizado'**
  String get settingsBackupNever;

  /// No description provided for @settingsBackupLastDate.
  ///
  /// In pt, this message translates to:
  /// **'Último backup: {date}'**
  String settingsBackupLastDate(String date);

  /// No description provided for @settingsBackupNoApiKeysNote.
  ///
  /// In pt, this message translates to:
  /// **'Por segurança, chaves de API nunca são incluídas nos backups.'**
  String get settingsBackupNoApiKeysNote;

  /// No description provided for @settingsBackupExportSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Backup completo exportado.'**
  String get settingsBackupExportSuccess;

  /// No description provided for @settingsBackupInvalidTitle.
  ///
  /// In pt, this message translates to:
  /// **'Backup inválido'**
  String get settingsBackupInvalidTitle;

  /// No description provided for @settingsBackupConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar backup?'**
  String get settingsBackupConfirmTitle;

  /// No description provided for @settingsBackupConfirmSummary.
  ///
  /// In pt, this message translates to:
  /// **'Pacotes: {packs} · Personalizados: {custom} · Personagens: {chars}'**
  String settingsBackupConfirmSummary(int packs, int custom, int chars);

  /// No description provided for @settingsBackupMergeOption.
  ///
  /// In pt, this message translates to:
  /// **'Mesclar por UUID'**
  String get settingsBackupMergeOption;

  /// No description provided for @settingsBackupReplaceOption.
  ///
  /// In pt, this message translates to:
  /// **'Substituir tudo'**
  String get settingsBackupReplaceOption;

  /// No description provided for @settingsBackupRestoreSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Backup restaurado: {added} adicionado(s), {updated} atualizado(s).'**
  String settingsBackupRestoreSuccess(int added, int updated);

  /// No description provided for @exportSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportar personagem'**
  String get exportSheetTitle;

  /// No description provided for @exportJsonTitle.
  ///
  /// In pt, this message translates to:
  /// **'JSON (.bromchar.json)'**
  String get exportJsonTitle;

  /// No description provided for @exportJsonSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Backup completo da ficha com conteúdo personalizado embutido.'**
  String get exportJsonSubtitle;

  /// No description provided for @exportMarkdownTitle.
  ///
  /// In pt, this message translates to:
  /// **'Markdown (.md)'**
  String get exportMarkdownTitle;

  /// No description provided for @exportMarkdownSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Resumo legível para Discord, Obsidian ou Notion.'**
  String get exportMarkdownSubtitle;

  /// No description provided for @exportCopyMarkdownTitle.
  ///
  /// In pt, this message translates to:
  /// **'Copiar Markdown'**
  String get exportCopyMarkdownTitle;

  /// No description provided for @exportCopyMarkdownSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Copia a ficha formatada para a área de transferência.'**
  String get exportCopyMarkdownSubtitle;

  /// No description provided for @exportPdfTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ficha em PDF (.pdf)'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Layout próprio A4 offline (até 3 páginas).'**
  String get exportPdfSubtitle;

  /// No description provided for @exportPdfGenerating.
  ///
  /// In pt, this message translates to:
  /// **'Gerando PDF...'**
  String get exportPdfGenerating;

  /// No description provided for @exportSuccessSnackbar.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo \"{filename}\" pronto.'**
  String exportSuccessSnackbar(String filename);

  /// No description provided for @exportMarkdownCopied.
  ///
  /// In pt, this message translates to:
  /// **'Ficha em Markdown copiada.'**
  String get exportMarkdownCopied;

  /// No description provided for @exportMissingContentBadge.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo ausente'**
  String get exportMissingContentBadge;

  /// No description provided for @importCharacterAction.
  ///
  /// In pt, this message translates to:
  /// **'Importar JSON'**
  String get importCharacterAction;

  /// No description provided for @importCharacterErrorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao importar personagem'**
  String get importCharacterErrorTitle;

  /// No description provided for @importCharacterConflictTitle.
  ///
  /// In pt, this message translates to:
  /// **'Personagem já existe'**
  String get importCharacterConflictTitle;

  /// No description provided for @importCharacterConflictBody.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma ficha local com o mesmo identificador de \"{name}\".'**
  String importCharacterConflictBody(String name);

  /// No description provided for @importCharacterReplace.
  ///
  /// In pt, this message translates to:
  /// **'Substituir existente'**
  String get importCharacterReplace;

  /// No description provided for @importCharacterKeepCopy.
  ///
  /// In pt, this message translates to:
  /// **'Importar como cópia'**
  String get importCharacterKeepCopy;

  /// No description provided for @importCharacterMissingPacksTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pacotes ausentes neste dispositivo'**
  String get importCharacterMissingPacksTitle;

  /// No description provided for @importCharacterMissingPacksBody.
  ///
  /// In pt, this message translates to:
  /// **'Este personagem usa pacotes não instalados ({packs}). Os itens não resolvidos ficarão marcados como \"Conteúdo ausente\".'**
  String importCharacterMissingPacksBody(String packs);

  /// No description provided for @importCharacterSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Personagem \"{name}\" importado.'**
  String importCharacterSuccess(String name);

  /// No description provided for @sourcesExportMyContentTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Exportar como pacote (.brompack.json)'**
  String get sourcesExportMyContentTooltip;

  /// No description provided for @sourcesExportMyContentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportar Meu Conteúdo'**
  String get sourcesExportMyContentTitle;

  /// No description provided for @sourcesExportMyContentNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do pacote'**
  String get sourcesExportMyContentNameLabel;

  /// No description provided for @sourcesExportMyContentIdLabel.
  ///
  /// In pt, this message translates to:
  /// **'ID do pacote (kebab-case)'**
  String get sourcesExportMyContentIdLabel;

  /// No description provided for @sourcesExportMyContentVersionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get sourcesExportMyContentVersionLabel;

  /// No description provided for @sourcesExportMyContentEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Crie ao menos uma magia ou item personalizado antes de exportar.'**
  String get sourcesExportMyContentEmpty;

  /// No description provided for @homeBackupReminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Faça um backup dos seus dados'**
  String get homeBackupReminderTitle;

  /// No description provided for @homeBackupReminderBody.
  ///
  /// In pt, this message translates to:
  /// **'Na Web, limpar os dados do navegador apaga fichas e conteúdos locais. Exporte um arquivo de backup para manter tudo seguro.'**
  String get homeBackupReminderBody;

  /// No description provided for @homeBackupReminderAction.
  ///
  /// In pt, this message translates to:
  /// **'Exportar backup'**
  String get homeBackupReminderAction;

  /// No description provided for @homeBackupReminderLater.
  ///
  /// In pt, this message translates to:
  /// **'Depois'**
  String get homeBackupReminderLater;

  /// No description provided for @aboutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sobre o Brom'**
  String get aboutTitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In pt, this message translates to:
  /// **'Versão 0.7.0 · D&D 5e SRD 5.1'**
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

  /// No description provided for @settingsAccountTile.
  ///
  /// In pt, this message translates to:
  /// **'Conta e sincronização (Supabase)'**
  String get settingsAccountTile;

  /// No description provided for @settingsAccountSignedOutSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Modo convidado/offline · dados apenas neste dispositivo'**
  String get settingsAccountSignedOutSubtitle;

  /// No description provided for @settingsAccountSignedInSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Conectado como {email}'**
  String settingsAccountSignedInSubtitle(String email);

  /// No description provided for @homeAccountTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Conta e sincronização na nuvem'**
  String get homeAccountTooltip;

  /// No description provided for @accountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conta e Sincronização'**
  String get accountTitle;

  /// No description provided for @accountSignInTab.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get accountSignInTab;

  /// No description provided for @accountSignUpTab.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get accountSignUpTab;

  /// No description provided for @accountEmailLabel.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get accountEmailLabel;

  /// No description provided for @accountPasswordLabel.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get accountPasswordLabel;

  /// No description provided for @accountPasswordHint.
  ///
  /// In pt, this message translates to:
  /// **'Mínimo de 6 caracteres'**
  String get accountPasswordHint;

  /// No description provided for @accountSignInAction.
  ///
  /// In pt, this message translates to:
  /// **'Entrar e sincronizar'**
  String get accountSignInAction;

  /// No description provided for @accountSignUpAction.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get accountSignUpAction;

  /// No description provided for @accountSignOutAction.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get accountSignOutAction;

  /// No description provided for @accountContinueOfflineAction.
  ///
  /// In pt, this message translates to:
  /// **'Continuar offline'**
  String get accountContinueOfflineAction;

  /// No description provided for @accountGuestCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Modo offline ativo'**
  String get accountGuestCardTitle;

  /// No description provided for @accountGuestCardBody.
  ///
  /// In pt, this message translates to:
  /// **'Suas fichas, campanhas e memórias continuam salvas localmente. Entre com e-mail e senha para sincronizar com o Postgres na nuvem com isolamento por usuário (RLS).'**
  String get accountGuestCardBody;

  /// No description provided for @accountSignedInAs.
  ///
  /// In pt, this message translates to:
  /// **'Conectado como {email}'**
  String accountSignedInAs(String email);

  /// No description provided for @accountConfirmEmailInfo.
  ///
  /// In pt, this message translates to:
  /// **'Conta criada! Confira seu e-mail para confirmar o cadastro antes de entrar.'**
  String get accountConfirmEmailInfo;

  /// No description provided for @accountSyncSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização bidirecional'**
  String get accountSyncSectionTitle;

  /// No description provided for @accountSyncNowAction.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar agora'**
  String get accountSyncNowAction;

  /// No description provided for @accountSyncingLabel.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizando dados...'**
  String get accountSyncingLabel;

  /// No description provided for @accountLastSyncNever.
  ///
  /// In pt, this message translates to:
  /// **'Última sincronização: nunca realizada'**
  String get accountLastSyncNever;

  /// No description provided for @accountLastSyncAt.
  ///
  /// In pt, this message translates to:
  /// **'Última sincronização: {date}'**
  String accountLastSyncAt(String date);

  /// No description provided for @accountSyncSuccessReport.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizado: {pushed} enviado(s), {pulled} recebido(s), {deleted} removido(s).'**
  String accountSyncSuccessReport(int pushed, int pulled, int deleted);

  /// No description provided for @accountSyncUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'Tudo em dia entre este dispositivo e a nuvem.'**
  String get accountSyncUpToDate;

  /// No description provided for @accountSyncError.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao sincronizar: {error}'**
  String accountSyncError(String error);

  /// No description provided for @accountSecurityNote.
  ///
  /// In pt, this message translates to:
  /// **'Isolamento e privacidade: o acesso no Supabase é protegido por políticas RLS por usuário autenticado. Suas chaves de API de IA (BYOK) permanecem exclusivamente no dispositivo (nunca sobem para a nuvem).'**
  String get accountSecurityNote;

  /// No description provided for @accountValidationEmailRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe um e-mail válido.'**
  String get accountValidationEmailRequired;

  /// No description provided for @accountValidationPasswordShort.
  ///
  /// In pt, this message translates to:
  /// **'A senha deve ter pelo menos 6 caracteres.'**
  String get accountValidationPasswordShort;

  /// No description provided for @accountOfflineUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização em nuvem indisponível neste ambiente offline.'**
  String get accountOfflineUnavailable;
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
