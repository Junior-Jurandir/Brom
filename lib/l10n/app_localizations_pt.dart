// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Brom';

  @override
  String get appSubtitle => 'Companheiro de D&D 5e (SRD 5.1) e Mestre IA';

  @override
  String get navHome => 'Início';

  @override
  String get navCharacters => 'Personagens';

  @override
  String get navCompendium => 'Compêndio';

  @override
  String get navCampaigns => 'Campanhas';

  @override
  String get navBrom => 'Brom';

  @override
  String get homeGreetingTitle => 'Bem-vindo à lareira, viajante';

  @override
  String get homeGreetingBody =>
      'O Brom está sendo preparado para a sua mesa com as regras do SRD 5.1 em português.';

  @override
  String get homeActiveSourcesCardTitle => 'Fontes de conteúdo';

  @override
  String get homeActiveSourcesSummary => 'SRD 5.1 ativo (base padrão)';

  @override
  String get homeOpenSources => 'Gerenciar fontes';

  @override
  String get homeOpenSettings => 'Configurações';

  @override
  String get homeOpenAbout => 'Sobre e licenças';

  @override
  String get sourcesTitle => 'Fontes de conteúdo';

  @override
  String get sourcesBuiltInLabel => 'Embutida';

  @override
  String get sourcesSrdDescription =>
      'System Reference Document 5.1 (D&D 5e 2014) em pt-BR sob licença CC-BY-4.0.';

  @override
  String get sourcesImportHint =>
      'No marco M1 você poderá importar pacotes adicionais (.brompack.json) e gerenciar o Meu Conteúdo.';

  @override
  String get charactersTitle => 'Personagens';

  @override
  String get charactersEmptyTitle => 'Nenhum personagem ainda';

  @override
  String get charactersEmptyBody =>
      'O construtor guiado de fichas (SRD 5.1) chegará no marco M2.';

  @override
  String get compendiumTitle => 'Compêndio';

  @override
  String get compendiumTabSpells => 'Magias';

  @override
  String get compendiumTabItems => 'Itens';

  @override
  String get compendiumSpellsEmptyBody =>
      'As 319 magias do SRD 5.1 em pt-BR e a criação de magias personalizadas entram no marco M1.';

  @override
  String get compendiumItemsEmptyBody =>
      'O catálogo de armas, armaduras e itens mágicos em pt-BR entra no marco M1.';

  @override
  String get campaignsTitle => 'Campanhas';

  @override
  String get campaignsEmptyTitle => 'Nenhuma campanha registrada';

  @override
  String get campaignsEmptyBody =>
      'O registro de campanhas, diário de sessões e vínculo de fichas entra no marco M5.';

  @override
  String get bromTitle => 'Brom · Mestre IA';

  @override
  String get bromQuote =>
      '\"Puxe uma cadeira, viajante. A lareira ainda tem brasas, e eu ainda tenho histórias.\"';

  @override
  String get bromSetupHint =>
      'As sessões solo com o Brom e a configuração de chaves (Groq, Hugging Face e Anthropic) entram no marco M6.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsThemeSection => 'Aparência';

  @override
  String get settingsThemeLight => 'Claro (Pergaminho)';

  @override
  String get settingsThemeDark => 'Escuro (Noite)';

  @override
  String get settingsThemeSystem => 'Seguir sistema';

  @override
  String get settingsUnitsSection => 'Unidades de medida';

  @override
  String get settingsUnitsMetric => 'Métrico (1,5 m / 0,5 kg)';

  @override
  String get settingsUnitsImperial => 'Imperial (5 ft / 1 lb)';

  @override
  String get settingsAboutTile => 'Sobre o Brom e licenças';

  @override
  String get aboutTitle => 'Sobre o Brom';

  @override
  String get aboutVersionLabel => 'Versão 0.1.0 (Fundação M0)';

  @override
  String get aboutSrdLicenseTitle => 'Licença SRD 5.1 (CC-BY-4.0)';

  @override
  String get aboutSrdLicenseBody =>
      'Este aplicativo utiliza material do System Reference Document 5.1 (\"SRD 5.1\") da Wizards of the Coast LLC, licenciado sob Creative Commons Attribution 4.0 International (CC-BY-4.0).';

  @override
  String get aboutTranslationTitle => 'Tradução pt-BR';

  @override
  String get aboutTranslationBody =>
      'Traduções baseadas no módulo decito/dnd5e-pt-br (decito, java3040, MagelaCE), usadas com permissão.';
}
