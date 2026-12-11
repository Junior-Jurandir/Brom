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
  String get commonSave => 'Salvar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonDelete => 'Excluir';

  @override
  String get commonConfirm => 'Confirmar';

  @override
  String get commonClearFilters => 'Limpar filtros';

  @override
  String get commonAll => 'Todos';

  @override
  String get commonYes => 'Sim';

  @override
  String get commonNo => 'Não';

  @override
  String get commonErrorLoading => 'Erro ao carregar conteúdo.';

  @override
  String get badgeSrd => 'SRD';

  @override
  String get badgeCustomSpell => 'Personalizada';

  @override
  String get badgeCustomItem => 'Personalizado';

  @override
  String get badgeMyContent => 'Meu Conteúdo';

  @override
  String get badgeEnglishFallback => 'EN';

  @override
  String get onboardingTitle => 'Bem-vindo ao Brom';

  @override
  String get onboardingSubtitle =>
      'Seu companheiro de D&D 5e offline-first e Mestre IA.';

  @override
  String get onboardingSrdTitle => 'Regras SRD 5.1 embutidas';

  @override
  String get onboardingSrdBody =>
      'O Brom traz o System Reference Document 5.1 (D&D 5e 2014) em português sob licença CC-BY-4.0, com 319 magias e centenas de itens.';

  @override
  String get onboardingPacksTitle => 'Conteúdo adicional e homebrew';

  @override
  String get onboardingPacksBody =>
      'Livros protegidos não vêm no app, mas você pode importar pacotes próprios ou da sua mesa (.brompack.json) e criar magias/itens personalizados.';

  @override
  String get onboardingBackupTitle => 'Offline-first com nuvem opcional';

  @override
  String get onboardingBackupBody =>
      'Jogue como convidado no dispositivo ou entre com sua conta para sincronizar fichas, campanhas e memórias no Supabase. Você também pode exportar backups manuais quando quiser.';

  @override
  String get onboardingImportOptional => 'Importar pacote (.brompack.json)';

  @override
  String get onboardingContinueAsGuest => 'Continuar como convidado';

  @override
  String get onboardingGuestHint =>
      'Seus dados ficam salvos offline neste dispositivo. Você pode entrar ou criar uma conta depois em Configurações.';

  @override
  String get onboardingOrDivider => 'ou';

  @override
  String get homeGreetingTitle => 'Bem-vindo à lareira, viajante';

  @override
  String get homeGreetingBody =>
      'Consulte o compêndio em português, gerencie suas fontes de conteúdo e prepare seus heróis.';

  @override
  String get homeRecentCharactersTitle => 'Personagens recentes';

  @override
  String get homeRecentCharactersEmpty => 'Nenhum personagem criado ainda.';

  @override
  String get homeCreateCharacterCta => 'Criar personagem';

  @override
  String get homeActiveSourcesCardTitle => 'Fontes de conteúdo';

  @override
  String homeActiveSourcesSummary(
    int activePacks,
    int spellsCount,
    int itemsCount,
  ) {
    return '$activePacks fontes ativas · $spellsCount magias · $itemsCount itens';
  }

  @override
  String get homeOpenSources => 'Gerenciar fontes';

  @override
  String get homeOpenSettings => 'Configurações';

  @override
  String get homeOpenAbout => 'Sobre e licenças';

  @override
  String get sourcesTitle => 'Fontes de conteúdo';

  @override
  String get sourcesInstalledSection => 'Fontes disponíveis no dispositivo';

  @override
  String get sourcesCatalogSection => 'Catálogo de fontes conhecidas (5e 2014)';

  @override
  String get sourcesCatalogHint =>
      'Livros comerciais não vêm embutidos. O status muda automaticamente se você importar um pacote correspondente.';

  @override
  String get sourcesBuiltInLabel => 'Embutida';

  @override
  String get sourcesImportedLabel => 'Importada';

  @override
  String get sourcesNotAvailableLabel => 'Não disponível (importe um pacote)';

  @override
  String get sourcesImportButton => 'Importar pacote (.brompack.json)';

  @override
  String sourcesImportSuccess(String name, int spells, int items) {
    return 'Pacote \"$name\" importado ($spells magias, $items itens).';
  }

  @override
  String get sourcesImportErrorTitle => 'Não foi possível importar o pacote';

  @override
  String get sourcesOverwriteTitle => 'Pacote já existente';

  @override
  String sourcesOverwriteBody(Object name) {
    return 'Já existe um pacote com o mesmo identificador (\"$name\"). Deseja substituí-lo?';
  }

  @override
  String get sourcesDeletePackTitle => 'Remover pacote importado?';

  @override
  String sourcesDeletePackBody(Object name) {
    return 'As entradas de \"$name\" deixarão de aparecer no compêndio e em fichas que dependam dele.';
  }

  @override
  String get charactersTitle => 'Personagens';

  @override
  String get charactersEmptyTitle => 'Nenhum personagem ainda';

  @override
  String get charactersEmptyBody =>
      'Crie seu primeiro herói seguindo as regras do SRD 5.1.';

  @override
  String get charactersNewButton => 'Novo personagem';

  @override
  String get charactersSearchHint =>
      'Buscar personagem por nome, raça ou classe...';

  @override
  String get charactersEmptySearch =>
      'Nenhum personagem encontrado para a busca atual.';

  @override
  String charactersLevelBadge(int level) {
    return 'Nível $level';
  }

  @override
  String get charactersDuplicate => 'Duplicar';

  @override
  String get charactersDeleteTitle => 'Excluir personagem?';

  @override
  String charactersDeleteBody(String name) {
    return 'Tem certeza que deseja excluir \"$name\"? Esta ação não pode ser desfeita.';
  }

  @override
  String charactersDuplicatedSnackbar(String name) {
    return 'Cópia de \"$name\" criada.';
  }

  @override
  String get builderTitle => 'Novo personagem (Nível 1)';

  @override
  String builderStepLabel(int current, int total, String title) {
    return 'Passo $current de $total · $title';
  }

  @override
  String get builderBack => 'Voltar';

  @override
  String get builderNext => 'Avançar';

  @override
  String get builderSave => 'Salvar personagem';

  @override
  String get builderStepRace => 'Raça';

  @override
  String get builderStepClass => 'Classe';

  @override
  String get builderStepAbilities => 'Atributos';

  @override
  String get builderStepBackground => 'Antecedente';

  @override
  String get builderStepProficiencies => 'Proficiências';

  @override
  String get builderStepEquipment => 'Equipamento';

  @override
  String get builderStepSpells => 'Magias';

  @override
  String get builderStepDetails => 'Detalhes';

  @override
  String get builderStepReview => 'Revisão';

  @override
  String get builderFreeModeLabel => 'Modo livre';

  @override
  String get builderFreeModeTooltip =>
      'Permite salvar e escolher opções mesmo que ultrapassem limites do SRD 5.1.';

  @override
  String builderSpeedFt(int speed) {
    return '$speed pés';
  }

  @override
  String builderDarkvision(int ft) {
    return 'Visão no Escuro $ft pés';
  }

  @override
  String get builderSubraceTitle => 'Sub-raça';

  @override
  String get builderTraitsTitle => 'Traços raciais';

  @override
  String get builderDraconicAncestryTitle => 'Ancestralidade Dracônica';

  @override
  String get builderDraconicAncestryHint =>
      'Escolha agora a linhagem do dragão (define sua Arma de Sopro e resistência elemental).';

  @override
  String builderHitDie(int die) {
    return 'Dado de Vida: d$die';
  }

  @override
  String get builderSavingThrowsLabel => 'Salvaguardas';

  @override
  String get builderSubclassLevel1Title => 'Subclasse (Nível 1)';

  @override
  String builderSubclassLaterTitle(int level) {
    return 'Subclasse desbloqueada no nível $level';
  }

  @override
  String builderSubclassLaterBody(int level, String subclasses) {
    return 'No SRD 5.1 esta classe escolhe sua subclasse ao avançar ao nível $level: $subclasses. Você a selecionará na evolução.';
  }

  @override
  String get builderClassHelpTooltip =>
      'Seu Dado de Vida define os Pontos de Vida no 1º nível (máximo do dado + mod. de CON). Algumas classes escolhem sua subclasse já no nível 1.';

  @override
  String get builderAbilitiesHelpTooltip =>
      'Compra de Pontos dá 27 pontos (valores 8 a 15, regra oficial 5e). Conjunto Padrão usa [15, 14, 13, 12, 10, 8]. Rolar 4d6 descarta o menor dado. Com Modo Livre ativado, o modo Manual permite definir valores base até 20.';

  @override
  String get builderMethodPointBuy => 'Compra (27 pts)';

  @override
  String get builderMethodStandardArray => 'Conjunto Padrão';

  @override
  String get builderMethodRolled => 'Rolar 4d6';

  @override
  String get builderMethodManual => 'Manual';

  @override
  String get builderPointBuyOfficialHint =>
      'Pelo SRD 5.1, a compra vai de 8 a 15 antes dos bônus raciais. Ative o Modo Livre acima para definir valores manualmente até 20.';

  @override
  String get builderManualModeHint =>
      'Modo Manual ativo: ajuste livremente cada atributo base entre 1 e 20.';

  @override
  String builderPointsRemaining(int points) {
    return 'Pontos restantes: $points';
  }

  @override
  String get builderRerollAll => 'Rolar tudo novamente';

  @override
  String builderRaceAbilityPickTitle(int count) {
    return 'Escolha +$count em atributos distintos';
  }

  @override
  String get builderTotalPrefix => 'Total';

  @override
  String get builderBackgroundSkills => 'Perícias concedidas';

  @override
  String get builderBackgroundFeature => 'Característica do antecedente';

  @override
  String get builderSrdBackgroundBanner =>
      'O SRD 5.1 gratuito inclui apenas o antecedente Acólito e a regra de criar um Antecedente Personalizado (2 perícias + 2 idiomas/ferramentas). Outros antecedentes podem ser importados em Fontes.';

  @override
  String get builderCustomBgTitle => 'Antecedente Personalizado (SRD 5.1)';

  @override
  String get builderCustomBgSubtitle =>
      'Escolha 2 perícias, 2 idiomas ou ferramentas e um nome para seu antecedente.';

  @override
  String get builderCustomBgNameLabel => 'Nome do antecedente personalizado';

  @override
  String builderCustomBgSkillsTitle(int chosen) {
    return 'Perícias ($chosen/2)';
  }

  @override
  String builderCustomBgExtrasTitle(int chosen) {
    return 'Idiomas e ferramentas ($chosen/2)';
  }

  @override
  String get builderCustomBgFeatureNameLabel =>
      'Nome da característica (opcional)';

  @override
  String get builderCustomBgFeatureDescLabel =>
      'Descrição da característica (opcional)';

  @override
  String get builderCustomBgDefaultName => 'Antecedente Personalizado';

  @override
  String builderClassSkillsTitle(int chosen, int max) {
    return 'Perícias da classe ($chosen/$max)';
  }

  @override
  String builderRaceSkillsTitle(int chosen, int max) {
    return 'Perícias raciais ($chosen/$max)';
  }

  @override
  String builderLanguagesTitle(int chosen, int max) {
    return 'Idiomas adicionais ($chosen/$max)';
  }

  @override
  String builderToolsTitle(int chosen, int max) {
    return 'Ferramenta ou instrumento ($chosen/$max)';
  }

  @override
  String get builderHighElfCantripTitle =>
      'Truque de Alto Elfo (lista de Mago)';

  @override
  String get builderEquipModePackage => 'Pacote inicial da classe';

  @override
  String builderEquipModeGold(int gp) {
    return 'Ouro inicial ($gp PO média)';
  }

  @override
  String get builderEquipFixedTitle => 'Equipamento garantido';

  @override
  String get builderKitContainsPrefix => 'Contém:';

  @override
  String get builderSpellsNotCasterLvl1 =>
      'Esta classe não conjura magias no 1º nível.';

  @override
  String builderSpellsRuleKnownBanner(
    String className,
    int cantrips,
    int spells,
  ) {
    return 'Pelas regras do SRD 5.1, $className no 1º nível conhece $cantrips truque(s) e $spells magia(s) de 1º círculo. Ative Modo Livre acima para remover os limites.';
  }

  @override
  String builderSpellsRulePreparedBanner(
    String className,
    int cantrips,
    int prepared,
  ) {
    return 'Pelas regras do SRD 5.1, $className no 1º nível conhece $cantrips truque(s) e tem acesso a toda a lista de 1º círculo (prepara até $prepared por dia após descanso longo).';
  }

  @override
  String get builderSpellsSearchHint => 'Buscar magia na lista...';

  @override
  String builderSpellsLimitReached(int limit) {
    return 'Limite do 1º nível pelo SRD 5.1 atingido ($limit). Desmarque outra ou ative Modo Livre.';
  }

  @override
  String get builderSpellsViewDescription =>
      'Toque para ver a descrição completa';

  @override
  String builderSpellsCantripsSection(int chosen, int max) {
    return 'Truques ($chosen/$max)';
  }

  @override
  String get builderSpellsFirstCircleSection => 'Magias de 1º Círculo';

  @override
  String builderSpellsKnownLimit(int chosen, int max) {
    return 'Escolhidas: $chosen/$max';
  }

  @override
  String builderSpellsPreparedInfo(int limit) {
    return 'Classe de preparação: você poderá preparar até $limit magias após descanso longo.';
  }

  @override
  String get builderAlwaysPreparedTag => 'Sempre preparada';

  @override
  String get builderNameLabel => 'Nome do personagem';

  @override
  String get builderDefaultHeroName => 'Herói Sem Nome';

  @override
  String get builderAlignmentLabel => 'Tendência';

  @override
  String get builderPersonalityLabel => 'Traços de personalidade';

  @override
  String get builderIdealsLabel => 'Ideais';

  @override
  String get builderBondsLabel => 'Vínculos';

  @override
  String get builderFlawsLabel => 'Defeitos';

  @override
  String get builderBackstoryLabel => 'História';

  @override
  String get builderReviewReady => 'Tudo pronto conforme as regras do SRD 5.1!';

  @override
  String get builderReviewPendingTitle => 'Pendências (você ainda pode salvar)';

  @override
  String get sheetHpLabel => 'Pontos de Vida';

  @override
  String sheetTempHpLabel(int temp) {
    return 'Temp: +$temp';
  }

  @override
  String get sheetAcLabel => 'CA';

  @override
  String get sheetInitiativeLabel => 'Iniciativa';

  @override
  String get sheetSpeedLabel => 'Deslocamento';

  @override
  String get sheetProficiencyLabel => 'Proficiência';

  @override
  String get sheetPassivePerceptionLabel => 'Perc. Passiva';

  @override
  String get sheetDamageAction => 'Dano';

  @override
  String get sheetHealAction => 'Cura';

  @override
  String get sheetShortRestAction => 'Descanso Curto';

  @override
  String get sheetLongRestAction => 'Descanso Longo';

  @override
  String get sheetShortRestTitle => 'Descanso Curto';

  @override
  String get sheetShortRestBody =>
      'Recupera espaços de Pacto e permite gastar Dados de Vida disponíveis.';

  @override
  String sheetSpendHitDieLabel(int die) {
    return 'Gastar 1 Dado de Vida (d$die)';
  }

  @override
  String sheetHitDiceAvailable(int avail, int total) {
    return 'Disponíveis: $avail/$total';
  }

  @override
  String get sheetAmountPrompt => 'Quantidade';

  @override
  String get sheetLongRestCompleted =>
      'Descanso longo concluído: PV e espaços restaurados.';

  @override
  String get sheetBreakdownTitle => 'Detalhamento de cálculo';

  @override
  String get sheetBreakdownTotal => 'Total';

  @override
  String get sheetTabCombat => 'Combate';

  @override
  String get sheetTabSkills => 'Perícias';

  @override
  String get sheetTabSpells => 'Magias';

  @override
  String get sheetTabInventory => 'Inventário';

  @override
  String get sheetTabDetails => 'Detalhes';

  @override
  String get sheetSavingThrowsSection => 'Salvaguardas';

  @override
  String get sheetAttacksSection => 'Ataques';

  @override
  String get sheetFeaturesSection => 'Características e traços';

  @override
  String get sheetResistancesSection => 'Resistências';

  @override
  String get sheetSensesSection => 'Sentidos';

  @override
  String get sheetSkillPassivePrefix => 'Passiva';

  @override
  String get sheetSpellDcLabel => 'CD da Magia';

  @override
  String get sheetSpellAttackLabel => 'Ataque Mágico';

  @override
  String get sheetSpellSlotsSection => 'Espaços de Magia';

  @override
  String sheetPactSlotsLabel(int level) {
    return 'Magia de Pacto (Círculo $level)';
  }

  @override
  String sheetSpellCircleTitle(int circle) {
    return '$circleº Círculo';
  }

  @override
  String get sheetCantripsTitle => 'Truques';

  @override
  String get sheetNoSpellsYet => 'Nenhuma magia vinculada ainda.';

  @override
  String sheetCarryWeightLabel(String carried, String capacity) {
    return 'Carga: $carried / $capacity';
  }

  @override
  String get sheetEncumberedLabel => 'Sobrecarregado';

  @override
  String sheetAttunementLabel(int used, int max) {
    return 'Sintonização: $used/$max';
  }

  @override
  String get sheetEquippedLabel => 'Equipado';

  @override
  String get sheetAttunedLabel => 'Sintonizado';

  @override
  String sheetKitItemsCount(int count) {
    return 'Kit com $count itens internos';
  }

  @override
  String get sheetNoItemsYet => 'Inventário vazio.';

  @override
  String get sheetLanguagesSection => 'Idiomas';

  @override
  String get sheetProficienciesSection => 'Proficiências';

  @override
  String get sheetNotFound => 'Personagem não encontrado.';

  @override
  String get sheetTempHpAction => 'PV Temp';

  @override
  String get sheetInspirationLabel => 'Inspiração';

  @override
  String sheetXpLabel(int xp, String next) {
    return 'XP: $xp / $next';
  }

  @override
  String get sheetMilestoneLabel => 'Progressão por Marco';

  @override
  String get sheetAddXpAction => '+XP';

  @override
  String get sheetProgressionToggleTooltip => 'Alternar XP / Marco';

  @override
  String get sheetLevelUpAction => 'Subir de nível';

  @override
  String get sheetUndoLevelAction => 'Desfazer último nível';

  @override
  String get sheetUndoLevelTitle => 'Desfazer último nível?';

  @override
  String get sheetUndoLevelBody =>
      'Isso removerá o nível mais recente, suas melhorias e ajustes de PV.';

  @override
  String get sheetDeathSavesTitle => 'Salvaguardas contra Morte';

  @override
  String get sheetDeathSuccesses => 'Sucessos';

  @override
  String get sheetDeathFailures => 'Falhas';

  @override
  String get sheetResourcesSection => 'Recursos de classe e raça';

  @override
  String get sheetConditionsSection => 'Condições';

  @override
  String sheetExhaustionLabel(int level) {
    return 'Exaustão: Nível $level';
  }

  @override
  String get sheetLinkSpellAction => 'Vincular magia';

  @override
  String sheetLinkSpellTitle(String className) {
    return 'Vincular magia ($className)';
  }

  @override
  String sheetPreparedCounter(int used, int limit) {
    return 'Preparadas: $used/$limit';
  }

  @override
  String get sheetSpellPreparedLabel => 'Preparada';

  @override
  String get sheetSpellInSpellbookLabel => 'Grimório';

  @override
  String get sheetAddItemAction => 'Adicionar item';

  @override
  String get sheetAddItemTitle => 'Adicionar item ao inventário';

  @override
  String get sheetEditCurrencyTitle => 'Moedas';

  @override
  String get sheetConsolidateCoinsAction => 'Consolidar moedas';

  @override
  String get sheetItemNotesHint => 'Nota do item (opcional)';

  @override
  String get sheetEditItemNoteTitle => 'Editar nota do item';

  @override
  String get sheetAttunementLimitSnackbar =>
      'Limite de 3 itens sintonizados atingido (remova um ou ative Modo Livre).';

  @override
  String get sheetNotesSection => 'Notas';

  @override
  String get sheetNotesSavedSnackbar => 'Notas salvas.';

  @override
  String get sheetPortraitAction => 'Alterar retrato';

  @override
  String get sheetPortraitClearAction => 'Remover retrato';

  @override
  String get diceRollerTitle => 'Rolador de dados';

  @override
  String get diceModeNormal => 'Normal';

  @override
  String get diceModeAdvantage => 'Vantagem';

  @override
  String get diceModeDisadvantage => 'Desvantagem';

  @override
  String get diceRollAgain => 'Rolar novamente';

  @override
  String get diceRollDamage => 'Rolar dano';

  @override
  String get diceNaturalRoll => 'Natural';

  @override
  String get diceCritLabel => 'CRÍTICO!';

  @override
  String get diceFumbleLabel => 'FALHA CRÍTICA';

  @override
  String diceTotalResult(int total) {
    return 'Resultado: $total';
  }

  @override
  String get diceViewBreakdown => 'Ver cálculo';

  @override
  String get diceFreeRollButton => 'Rolar';

  @override
  String get diceCountLabel => 'Quantidade';

  @override
  String get diceModifierLabel => 'Modificador';

  @override
  String levelUpTitle(int from, int to) {
    return 'Subir de nível ($from → $to)';
  }

  @override
  String get levelUpChooseClass => 'Escolha a classe para este nível';

  @override
  String levelUpClassLevelTag(int level) {
    return 'Vai ao nível $level';
  }

  @override
  String get levelUpMulticlassPrereqWarning =>
      'Pré-requisito de multiclasse não atendido';

  @override
  String get levelUpHpTitle => 'Pontos de Vida do nível';

  @override
  String levelUpHpAverageOption(int avg) {
    return 'Média (+$avg)';
  }

  @override
  String levelUpHpRollOption(int die) {
    return 'Rolar d$die';
  }

  @override
  String get levelUpRollDieButton => 'Rolar';

  @override
  String get levelUpSubclassTitle => 'Escolha sua Subclasse';

  @override
  String get levelUpAsiTitle => 'Aumento no Valor de Atributo (+2 pontos)';

  @override
  String levelUpMulticlassSkillsTitle(int chosen, int max) {
    return 'Perícias de multiclasse ($chosen/$max)';
  }

  @override
  String get levelUpUnlockedFeaturesTitle =>
      'Novas características desbloqueadas';

  @override
  String levelUpConfirmButton(int level) {
    return 'Confirmar Nível $level';
  }

  @override
  String get compendiumLinkSpellCta => 'Vincular a um personagem';

  @override
  String get compendiumAddToInventoryCta => 'Adicionar ao inventário';

  @override
  String get compendiumNoCharactersHint =>
      'Crie um personagem primeiro para vincular.';

  @override
  String compendiumLinkedSpellSnackbar(String name) {
    return 'Magia vinculada a $name.';
  }

  @override
  String compendiumAddedItemSnackbar(String name) {
    return 'Item adicionado ao inventário de $name.';
  }

  @override
  String get compendiumSpellNotEligibleTitle => 'Restrição SRD 5.1';

  @override
  String get compendiumTitle => 'Compêndio';

  @override
  String get compendiumTabSpells => 'Magias';

  @override
  String get compendiumTabItems => 'Itens';

  @override
  String get compendiumSearchSpellsHint => 'Buscar magia (pt-BR ou inglês)...';

  @override
  String get compendiumSearchItemsHint => 'Buscar item (pt-BR ou inglês)...';

  @override
  String get compendiumEmptyResults =>
      'Nenhuma entrada encontrada com os filtros atuais.';

  @override
  String get compendiumFiltersButton => 'Filtros';

  @override
  String get compendiumFilterFavoritesOnly => 'Favoritas';

  @override
  String get compendiumFilterCustomOnly => 'Personalizadas';

  @override
  String get compendiumFilterRitualOnly => 'Ritual';

  @override
  String get compendiumFilterConcentrationOnly => 'Concentração';

  @override
  String get compendiumFilterAttunementOnly => 'Requer Sintonização';

  @override
  String get compendiumFilterCircle => 'Círculo';

  @override
  String get compendiumFilterSchool => 'Escola';

  @override
  String get compendiumFilterClass => 'Classe';

  @override
  String get compendiumFilterSource => 'Fonte';

  @override
  String get compendiumFilterCategory => 'Categoria';

  @override
  String get compendiumFilterRarity => 'Raridade';

  @override
  String get compendiumNewSpell => 'Nova magia';

  @override
  String get compendiumNewItem => 'Novo item';

  @override
  String get spellCantrip => 'Truque';

  @override
  String spellCircleLabel(int level) {
    return '$levelº Círculo';
  }

  @override
  String get spellCastingTime => 'Tempo de conjuração';

  @override
  String get spellRange => 'Alcance';

  @override
  String get spellComponents => 'Componentes';

  @override
  String get spellDuration => 'Duração';

  @override
  String get spellClasses => 'Classes';

  @override
  String get spellHigherLevels => 'Em Círculos Superiores';

  @override
  String get spellDuplicateCustom => 'Duplicar como personalizada';

  @override
  String get spellFavoriteTooltip => 'Favoritar magia';

  @override
  String get spellDeleteTitle => 'Excluir magia personalizada?';

  @override
  String spellDeleteBody(String name) {
    return 'Tem certeza que deseja excluir \"$name\"?';
  }

  @override
  String get spellNotFound => 'Magia não encontrada.';

  @override
  String get spellEditorNewTitle => 'Nova magia personalizada';

  @override
  String get spellEditorEditTitle => 'Editar magia personalizada';

  @override
  String get spellEditorNamePt => 'Nome em português';

  @override
  String get spellEditorNameEn => 'Nome em inglês (opcional)';

  @override
  String get spellEditorNameRequired => 'Informe o nome da magia.';

  @override
  String get spellEditorLevel => 'Círculo';

  @override
  String get spellEditorSchool => 'Escola';

  @override
  String get spellEditorCastingAmount => 'Qtd. tempo';

  @override
  String get spellEditorCastingUnit => 'Unidade de conjuração';

  @override
  String get spellEditorRangeType => 'Tipo de alcance';

  @override
  String get spellEditorRangeFeet => 'Distância (pés, ex.: 60)';

  @override
  String get spellEditorDurationType => 'Tipo de duração';

  @override
  String get spellEditorDurationAmount => 'Qtd. duração';

  @override
  String get spellEditorDurationUnit => 'Unidade de duração';

  @override
  String get spellEditorMaterial => 'Componente material (opcional)';

  @override
  String get spellEditorDescription => 'Descrição';

  @override
  String get spellEditorDescriptionRequired => 'Informe a descrição da magia.';

  @override
  String get spellEditorHigherLevels => 'Em Círculos Superiores (opcional)';

  @override
  String get itemCategoryLabel => 'Categoria';

  @override
  String get itemRarityLabel => 'Raridade';

  @override
  String get itemCostLabel => 'Custo';

  @override
  String get itemWeightLabel => 'Peso';

  @override
  String get itemAttunementLabel => 'Sintonização';

  @override
  String get itemAttunementRequired => 'Requer sintonização';

  @override
  String get itemWeaponSection => 'Dados da arma';

  @override
  String get itemWeaponDamage => 'Dano';

  @override
  String get itemWeaponProperties => 'Propriedades';

  @override
  String get itemWeaponRange => 'Alcance da arma';

  @override
  String get itemArmorSection => 'Dados da armadura';

  @override
  String get itemArmorBaseAc => 'CA base';

  @override
  String get itemArmorStrengthReq => 'Força mínima';

  @override
  String get itemArmorStealthDisadvantage => 'Desvantagem em Furtividade';

  @override
  String get itemMagicBonusSection => 'Bônus mágicos';

  @override
  String get itemPackContentsSection => 'Conteúdo do kit';

  @override
  String get itemDuplicateCustom => 'Duplicar como personalizado';

  @override
  String get itemFavoriteTooltip => 'Favoritar item';

  @override
  String get itemDeleteTitle => 'Excluir item personalizado?';

  @override
  String itemDeleteBody(String name) {
    return 'Tem certeza que deseja excluir \"$name\"?';
  }

  @override
  String get itemNotFound => 'Item não encontrado.';

  @override
  String get itemEditorNewTitle => 'Novo item personalizado';

  @override
  String get itemEditorEditTitle => 'Editar item personalizado';

  @override
  String get itemEditorNamePt => 'Nome em português';

  @override
  String get itemEditorNameEn => 'Nome em inglês (opcional)';

  @override
  String get itemEditorNameRequired => 'Informe o nome do item.';

  @override
  String get itemEditorCostGp => 'Custo em PO (opcional)';

  @override
  String get itemEditorWeightLb => 'Peso em libras (opcional)';

  @override
  String get itemEditorDescription => 'Descrição';

  @override
  String get itemEditorDescriptionRequired => 'Informe a descrição do item.';

  @override
  String get itemEditorDamageDice => 'Dado de dano (ex.: 1d8)';

  @override
  String get itemEditorDamageType => 'Tipo de dano';

  @override
  String get itemEditorBaseAc => 'CA base (ex.: 14)';

  @override
  String get itemEditorMagicAc => 'Bônus na CA (opcional)';

  @override
  String get itemEditorMagicAttack => 'Bônus de ataque (opcional)';

  @override
  String get itemEditorMagicDamage => 'Bônus de dano (opcional)';

  @override
  String get campaignsTitle => 'Campanhas';

  @override
  String get campaignsEmptyTitle => 'Nenhuma campanha registrada';

  @override
  String get campaignsEmptyBody =>
      'Crie uma campanha para acompanhar o grupo, o diário de sessões, PNJs e missões ou importe um arquivo .bromcampaign.json.';

  @override
  String get campaignsNewButton => 'Nova campanha';

  @override
  String get campaignsImportButton => 'Importar campanha';

  @override
  String get campaignsSearchHint => 'Buscar campanha ou mestre...';

  @override
  String get campaignsEmptySearch =>
      'Nenhuma campanha encontrada com este filtro.';

  @override
  String get campaignsFilterAll => 'Todas';

  @override
  String get campaignsFilterActive => 'Ativas';

  @override
  String get campaignsFilterPaused => 'Pausadas';

  @override
  String get campaignsFilterCompleted => 'Concluídas';

  @override
  String campaignsGmPrefix(String name) {
    return 'Mestre: $name';
  }

  @override
  String get campaignsGmBrom => 'Mestre: Brom (IA)';

  @override
  String campaignsPartyCount(int local, int ref) {
    return '$local jogável(is) · $ref de referência';
  }

  @override
  String get campaignsDeleteTitle => 'Excluir campanha?';

  @override
  String campaignsDeleteBody(String name) {
    return 'Tem certeza que deseja excluir \"$name\"? O diário e registros da campanha também serão removidos.';
  }

  @override
  String get campaignEditorNewTitle => 'Nova campanha';

  @override
  String get campaignEditorEditTitle => 'Editar campanha';

  @override
  String get campaignEditorNameLabel => 'Nome da campanha';

  @override
  String get campaignEditorNameRequired => 'Informe o nome da campanha.';

  @override
  String get campaignEditorSynopsisLabel => 'Sinopse / premissa';

  @override
  String get campaignEditorGmIsBromLabel => 'Brom será o Mestre';

  @override
  String get campaignEditorGmNameLabel => 'Nome do Mestre';

  @override
  String get campaignEditorStatusLabel => 'Status';

  @override
  String get campaignEditorSourcesLabel => 'Fontes usadas';

  @override
  String get campaignEditorCoverLabel => 'Imagem de capa (opcional)';

  @override
  String get campaignEditorPickCover => 'Escolher imagem';

  @override
  String get campaignEditorRemoveCover => 'Remover capa';

  @override
  String get campaignDetailNotFound => 'Campanha não encontrada.';

  @override
  String get campaignTabParty => 'Grupo';

  @override
  String get campaignTabDiary => 'Diário';

  @override
  String get campaignTabNotes => 'Registros';

  @override
  String get campaignLinkedCharsTitle => 'Personagens vinculados';

  @override
  String get campaignLinkedCharsEmpty =>
      'Nenhum personagem local vinculado ainda.';

  @override
  String get campaignLinkCharAction => 'Vincular personagem';

  @override
  String get campaignLinkCharNoneAvailable =>
      'Todos os personagens locais já estão vinculados ou não há fichas criadas.';

  @override
  String get campaignRefCharsTitle =>
      'Personagens de referência (somente leitura)';

  @override
  String get campaignRefCharsEmpty =>
      'Importe fichas (.bromchar.json) dos colegas de mesa para consultar aqui.';

  @override
  String get campaignImportRefAction => 'Importar ficha de referência';

  @override
  String get campaignRefReadOnlyBanner =>
      'Cópia de referência (somente leitura)';

  @override
  String get campaignRefSaveCopyAction => 'Salvar cópia editável';

  @override
  String get campaignRefCopySaved =>
      'Cópia editável salva em Meus Personagens.';

  @override
  String get campaignSessionsEmpty => 'Nenhuma sessão registrada ainda.';

  @override
  String get campaignNewSessionAction => 'Nova sessão';

  @override
  String get campaignEditSessionTitle => 'Editar sessão';

  @override
  String get campaignSessionNumberLabel => 'Sessão nº';

  @override
  String get campaignSessionDateLabel => 'Data';

  @override
  String get campaignSessionTitleLabel => 'Título da sessão';

  @override
  String get campaignSessionTitleRequired => 'Informe o título da sessão.';

  @override
  String get campaignSessionSummaryLabel => 'Resumo (suporta Markdown)';

  @override
  String get campaignSessionXpLabel => 'XP concedido';

  @override
  String get campaignSessionAddLoot => 'Adicionar item ao tesouro';

  @override
  String get campaignSessionCustomLootHint => 'Ou descreva item livre';

  @override
  String get campaignSessionRewardsApplied => 'Recompensas aplicadas';

  @override
  String get campaignSessionApplyRewardsAction => 'Aplicar XP/tesouro';

  @override
  String get campaignSessionApplyTitle => 'Aplicar recompensas aos personagens';

  @override
  String get campaignSessionSplitCurrencyLabel =>
      'Dividir moedas igualmente entre os selecionados';

  @override
  String get campaignSessionApplyNoTargets =>
      'Vincule ao menos um personagem local à campanha para aplicar recompensas.';

  @override
  String campaignSessionAppliedSnackbar(int count) {
    return 'Recompensas aplicadas a $count personagem(ns).';
  }

  @override
  String get campaignNotesEmpty => 'Nenhum registro nesta categoria.';

  @override
  String get campaignNewNoteAction => 'Novo registro';

  @override
  String get campaignEditNoteTitle => 'Editar registro';

  @override
  String get campaignNoteKindLabel => 'Categoria';

  @override
  String get campaignNoteTitleLabel => 'Título / Nome';

  @override
  String get campaignNoteTitleRequired => 'Informe o título do registro.';

  @override
  String get campaignNoteBodyLabel => 'Descrição / notas';

  @override
  String get campaignNoteTagsLabel => 'Marcadores (separados por vírgula)';

  @override
  String get campaignNoteQuestStatusLabel => 'Estado da missão';

  @override
  String get campaignExportAction => 'Exportar (.bromcampaign.json)';

  @override
  String get campaignImportErrorTitle => 'Erro ao importar campanha';

  @override
  String get campaignImportConflictTitle => 'Campanha já existe';

  @override
  String campaignImportConflictBody(String name) {
    return 'Já existe uma campanha local com o identificador de \"$name\".';
  }

  @override
  String campaignImportSuccess(String name) {
    return 'Campanha \"$name\" importada.';
  }

  @override
  String get homeActiveCampaignsTitle => 'Campanhas ativas';

  @override
  String get homeActiveCampaignsEmpty => 'Nenhuma campanha ativa';

  @override
  String get homeCreateCampaignCta => 'Criar campanha';

  @override
  String get homeContinueBromTitle => 'Continuar com o Brom';

  @override
  String get homeContinueBromSubtitle =>
      'Abrir a mesa do Mestre IA e iniciar uma aventura.';

  @override
  String homeContinueBromActiveSubtitle(String title) {
    return 'Retomar \"$title\"';
  }

  @override
  String get bromTitle => 'Brom · Mestre e Conselheiro';

  @override
  String get bromQuote =>
      '\"Puxe uma cadeira, viajante. A lareira ainda tem brasas, e eu ainda tenho histórias.\"';

  @override
  String get bromSetupHint =>
      'Converse com o Brom para tirar dúvidas do SRD 5.1, receber dicas para sua ficha ou analisar rotas de avanço e sinergia da campanha.';

  @override
  String get bromConfigureAiAction => 'Configurar chaves de IA';

  @override
  String bromActiveProviderLabel(String provider, String model) {
    return 'Provedor ativo: $provider · $model';
  }

  @override
  String get bromNoKeyBanner =>
      'Configure sua chave gratuita (Groq, Hugging Face ou Anthropic) para conversar com o Brom.';

  @override
  String get bromAdvisorSectionTitle => 'Conselheiro da Mesa';

  @override
  String get bromAdvisorNewButton => 'Nova consulta';

  @override
  String get bromAdvisorEmpty =>
      'Nenhuma consulta salva ainda. Comece uma conversa sobre sua ficha, campanha ou regras do SRD 5.1.';

  @override
  String get bromOneShotSectionTitle => 'Aventuras One-shot';

  @override
  String get bromOneShotNewButton => 'Nova One-shot';

  @override
  String get bromCampaignNewButton => 'Nova Campanha';

  @override
  String get bromModeOneShot => 'One-shot';

  @override
  String get bromModeCampaign => 'Campanha com Brom';

  @override
  String bromCampaignSessionBadge(int number) {
    return 'Campanha · Sessão $number';
  }

  @override
  String bromCampaignSessionTitle(int number) {
    return 'Sessão $number';
  }

  @override
  String bromEndSessionAction(int number) {
    return 'Encerrar Sessão $number';
  }

  @override
  String get bromEndSessionConfirmBody =>
      'Gerar a crônica no diário da campanha, consolidar memórias e pausar entre sessões?';

  @override
  String bromIntermissionTitle(int number) {
    return 'Intermissão · Sessão $number concluída';
  }

  @override
  String bromStartNextSessionButton(int number) {
    return 'Iniciar Sessão $number';
  }

  @override
  String get bromLevelUpBetweenSessions => 'Subir de nível';

  @override
  String get bromOpenMemoryAction => 'Memória do Brom';

  @override
  String get bromOpenCampaignAction => 'Abrir campanha';

  @override
  String get bromOpenBromTableAction => 'Abrir Mesa do Brom';

  @override
  String get bromMemoryTitle => 'Memória do Brom';

  @override
  String get bromMemoryEmpty =>
      'Nenhuma memória registrada ainda. Ao encerrar sessões ou usar ferramentas de registro, fatos aparecerão aqui.';

  @override
  String get bromMemoryEditedBadge => 'Editado por você';

  @override
  String get bromMemoryAddButton => 'Nova memória';

  @override
  String get bromMemoryEditTitle => 'Editar memória';

  @override
  String get bromMemoryKindLabel => 'Categoria';

  @override
  String get bromMemoryTitleLabel => 'Título';

  @override
  String get bromMemoryBodyLabel => 'Descrição / fato consolidado';

  @override
  String get bromMemoryKeywordsLabel =>
      'Palavras-chave (separadas por vírgula)';

  @override
  String get bromMemoryFilterAll => 'Todos';

  @override
  String get campaignTabMemory => 'Memória';

  @override
  String get bromOneShotEmpty =>
      'Nenhuma aventura one-shot iniciada ainda. Escolha um personagem e faça uma Sessão Zero rápida.';

  @override
  String get bromOneShotActiveBadge => 'Em andamento';

  @override
  String get bromOneShotCompletedBadge => 'Concluída';

  @override
  String bromOneShotTurnsLabel(int turns) {
    return '$turns turno(s)';
  }

  @override
  String get bromSessionZeroTitle => 'Sessão Zero · One-shot';

  @override
  String get bromSessionZeroCharLabel => 'Personagem';

  @override
  String get bromSessionZeroNoCharsTitle => 'Nenhum personagem salvo';

  @override
  String get bromSessionZeroNoCharsBody =>
      'Crie ou importe um personagem antes de iniciar uma one-shot com o Brom.';

  @override
  String get bromSessionZeroCreateCharAction => 'Criar personagem';

  @override
  String bromSessionZeroCompanionToggle(String name) {
    return 'Incluir companheiro PNJ ($name)';
  }

  @override
  String get bromSessionZeroCompanionRecommended =>
      'Recomendado para aventuras solo de nível 1–2.';

  @override
  String get bromSessionZeroToneLabel => 'Tom da aventura';

  @override
  String get bromSessionZeroDurationLabel => 'Duração estimada';

  @override
  String get bromSessionZeroThemeLabel => 'Tema ou gancho opcional';

  @override
  String get bromSessionZeroThemeHint =>
      'Ex.: resgate em ruínas submersas, mistério na estalagem...';

  @override
  String get bromSessionZeroLinesLabel => 'Linhas (proibições absolutas)';

  @override
  String get bromSessionZeroVeilsLabel => 'Véus (tratar fora de cena)';

  @override
  String get bromSessionZeroCustomSafetyHint => 'Adicionar tema...';

  @override
  String get bromSessionZeroShowDcToggle => 'Mostrar CD dos testes';

  @override
  String get bromSessionZeroShowDcHint =>
      'Desative para manter a dificuldade oculta até o resultado.';

  @override
  String get bromSessionZeroStartButton => 'Iniciar aventura';

  @override
  String get bromSessionZeroPreparing =>
      'Brom está tecendo o roteiro oculto...';

  @override
  String get bromSessionZeroMissingKeyTitle => 'Chave de IA necessária';

  @override
  String get bromSessionZeroMissingKeyBody =>
      'Configure uma chave (Groq, Hugging Face ou Anthropic) em Configurações para jogar com o Brom.';

  @override
  String bromTableHpPill(int current, int max) {
    return 'PV $current/$max';
  }

  @override
  String get bromTableQuickSheetTitle => 'Resumo rápido da ficha';

  @override
  String get bromTableOpenFullSheet => 'Abrir ficha completa';

  @override
  String bromTableCombatRound(int round) {
    return 'Combate · Rodada $round';
  }

  @override
  String get bromTableNextTurnAction => 'Próximo turno';

  @override
  String get bromTableEndCombatAction => 'Encerrar combate';

  @override
  String bromTablePendingRollBanner(String reason) {
    return 'Brom pediu um teste ($reason). Toque para rolar.';
  }

  @override
  String get bromTableRollNowButton => 'Rolar agora';

  @override
  String get bromTableRollAppTab => 'Rolar no app';

  @override
  String get bromTableRollPhysicalTab => 'Dado físico';

  @override
  String get bromTableRollPhysicalLabel => 'Resultado natural do d20 (1–20)';

  @override
  String get bromTableRollSubmitButton => 'Confirmar rolagem';

  @override
  String get bromTableRollAgainButton => 'Rolar d20';

  @override
  String get bromTableHiddenDcLabel => 'CD oculta';

  @override
  String bromTableShownDcLabel(int dc) {
    return 'CD $dc';
  }

  @override
  String get bromTableUndoAction => 'Desfazer';

  @override
  String get bromTableUndoneTag => 'Desfeito';

  @override
  String get bromTableUndoDoneSnackbar => 'Último evento desfeito na ficha.';

  @override
  String get bromTableXCardTooltip => 'Carta X (segurança de mesa)';

  @override
  String get bromTableXCardTitle => 'Acionar Carta X?';

  @override
  String get bromTableXCardBody =>
      'O Brom interromperá imediatamente esta cena sem questionar e mudará para um caminho seguro.';

  @override
  String get bromTableXCardTopicLabel => 'Tema ou elemento a evitar (opcional)';

  @override
  String get bromTableXCardConfirm => 'Redirecionar cena';

  @override
  String get bromTableInputHint => 'O que você faz?';

  @override
  String get bromTableFinishAdventure => 'Encerrar aventura';

  @override
  String get bromTableFinishConfirmBody =>
      'Gerar o resumo final e marcar esta one-shot como concluída?';

  @override
  String get bromTableExportMarkdown => 'Exportar crônica (.md)';

  @override
  String bromTableExportSuccess(String filename) {
    return 'Crônica \"$filename\" pronta.';
  }

  @override
  String get bromTableClosingSummaryTitle => 'Crônica Final da Aventura';

  @override
  String get bromTableToggleShowDc => 'Mostrar CD dos testes';

  @override
  String get bromTableHideDc => 'Ocultar CD dos testes';

  @override
  String get bromOneShotSoonTitle =>
      'One-shot Solo com o Brom (em breve no M6B)';

  @override
  String get bromOneShotSoonBody =>
      'Aventuras completas com Sessão Zero, roteiro oculto, rolagens honestas, combate em teatro da mente e Carta X entram na próxima etapa.';

  @override
  String get bromAdvisorTitle => 'Brom · Conselheiro';

  @override
  String get bromAdvisorNewTitle => 'Nova consulta';

  @override
  String get bromAdvisorAskShortcut => 'Pedir dica ao Brom';

  @override
  String get bromAdvisorCharacterLabel => 'Personagem';

  @override
  String get bromAdvisorCampaignLabel => 'Campanha';

  @override
  String get bromAdvisorNoneSelected => 'Nenhum';

  @override
  String get bromAdvisorReadOnlyNotice =>
      'Modo somente leitura: o Brom consulta o SRD, sua ficha e a campanha sem alterar dados.';

  @override
  String get bromAdvisorInputHint =>
      'Pergunte sobre táticas, magias, multiclasse ou regras...';

  @override
  String bromAdvisorConsultingTool(String tool) {
    return 'Consultando: $tool...';
  }

  @override
  String get bromAdvisorToolsUsedPrefix => 'Fontes consultadas';

  @override
  String bromAdvisorTokensLabel(int tokens) {
    return '$tokens tokens';
  }

  @override
  String get bromAdvisorTokenLimitWarning =>
      'Sessão longa: próximo do limite confortável de planos gratuitos. Considere abrir uma nova consulta.';

  @override
  String get bromAdvisorOpenSettingsAction => 'Abrir chaves de IA';

  @override
  String get bromAdvisorStarterTactics =>
      'Qual a melhor tática em combate para este personagem?';

  @override
  String get bromAdvisorStarterProgression =>
      'Compare rotas de avanço ou multiclasse para os próximos níveis.';

  @override
  String get bromAdvisorStarterParty =>
      'Analise a sinergia e lacunas do grupo desta campanha.';

  @override
  String get bromAdvisorStarterSrd =>
      'Quais magias ou itens do SRD 5.1 combinam com meu estilo de jogo?';

  @override
  String get settingsAiTile => 'Chaves e modelos de IA (Brom)';

  @override
  String get settingsAiTileSubtitle => 'Groq, Hugging Face, Anthropic · BYOK';

  @override
  String get aiSettingsTitle => 'Chaves e Modelos de IA';

  @override
  String get aiSettingsProviderLabel => 'Provedor padrão';

  @override
  String aiSettingsKeySavedMask(String masked) {
    return 'Chave salva: $masked';
  }

  @override
  String get aiSettingsKeyMissing =>
      'Nenhuma chave configurada para este provedor.';

  @override
  String get aiSettingsKeyFieldLabel => 'Chave de API';

  @override
  String get aiSettingsKeySaveAction => 'Salvar chave';

  @override
  String get aiSettingsKeySavedSnackbar =>
      'Chave salva em armazenamento seguro.';

  @override
  String get aiSettingsKeyDeletedSnackbar => 'Chave removida.';

  @override
  String get aiSettingsModelLabel => 'Modelo recomendado';

  @override
  String get aiSettingsCustomModelLabel => 'ID personalizado do modelo';

  @override
  String get aiSettingsNativeToolsLabel =>
      'Usar tool calling nativo (desative se o modelo falhar nas consultas)';

  @override
  String get aiSettingsTestConnection => 'Testar conexão';

  @override
  String get aiSettingsWebWarning =>
      'No navegador (Web), a chave é cifrada com WebCrypto e guardada localmente no armazenamento do navegador; evite usar em computadores públicos.';

  @override
  String get aiSettingsGuideTitle => 'Como gerar uma chave gratuita';

  @override
  String get aiSettingsGuideGroq =>
      '1. Acesse console.groq.com/keys\n2. Crie uma conta gratuita e clique em Create API Key.\n3. Cole a chave aqui (começa com gsk_). Planos gratuitos oferecem cota diária generosa para Llama e Qwen.';

  @override
  String get aiSettingsGuideHf =>
      '1. Acesse huggingface.co/settings/tokens\n2. Gere um token Fine-grained com permissão de \"Make calls to Inference Providers\".\n3. Cole o token aqui (começa com hf_).';

  @override
  String get aiSettingsGuideAnthropic =>
      '1. Acesse console.anthropic.com/settings/keys\n2. Crie uma chave de API (começa com sk-ant-).\n3. Exige créditos pré-pagos na conta Anthropic.';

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
  String get settingsBackupSection => 'Backup e restauração';

  @override
  String get settingsBackupExport =>
      'Exportar backup completo (.brombackup.json)';

  @override
  String get settingsBackupRestore => 'Restaurar backup';

  @override
  String get settingsBackupNever => 'Último backup: nunca realizado';

  @override
  String settingsBackupLastDate(String date) {
    return 'Último backup: $date';
  }

  @override
  String get settingsBackupNoApiKeysNote =>
      'Por segurança, chaves de API nunca são incluídas nos backups.';

  @override
  String get settingsBackupExportSuccess => 'Backup completo exportado.';

  @override
  String get settingsBackupInvalidTitle => 'Backup inválido';

  @override
  String get settingsBackupConfirmTitle => 'Restaurar backup?';

  @override
  String settingsBackupConfirmSummary(int packs, int custom, int chars) {
    return 'Pacotes: $packs · Personalizados: $custom · Personagens: $chars';
  }

  @override
  String get settingsBackupMergeOption => 'Mesclar por UUID';

  @override
  String get settingsBackupReplaceOption => 'Substituir tudo';

  @override
  String settingsBackupRestoreSuccess(int added, int updated) {
    return 'Backup restaurado: $added adicionado(s), $updated atualizado(s).';
  }

  @override
  String get exportSheetTitle => 'Exportar personagem';

  @override
  String get exportJsonTitle => 'JSON (.bromchar.json)';

  @override
  String get exportJsonSubtitle =>
      'Backup completo da ficha com conteúdo personalizado embutido.';

  @override
  String get exportMarkdownTitle => 'Markdown (.md)';

  @override
  String get exportMarkdownSubtitle =>
      'Resumo legível para Discord, Obsidian ou Notion.';

  @override
  String get exportCopyMarkdownTitle => 'Copiar Markdown';

  @override
  String get exportCopyMarkdownSubtitle =>
      'Copia a ficha formatada para a área de transferência.';

  @override
  String get exportPdfTitle => 'Ficha em PDF (.pdf)';

  @override
  String get exportPdfSubtitle => 'Layout próprio A4 offline (até 3 páginas).';

  @override
  String get exportPdfGenerating => 'Gerando PDF...';

  @override
  String exportSuccessSnackbar(String filename) {
    return 'Arquivo \"$filename\" pronto.';
  }

  @override
  String get exportMarkdownCopied => 'Ficha em Markdown copiada.';

  @override
  String get exportMissingContentBadge => 'Conteúdo ausente';

  @override
  String get importCharacterAction => 'Importar JSON';

  @override
  String get importCharacterErrorTitle => 'Erro ao importar personagem';

  @override
  String get importCharacterConflictTitle => 'Personagem já existe';

  @override
  String importCharacterConflictBody(String name) {
    return 'Já existe uma ficha local com o mesmo identificador de \"$name\".';
  }

  @override
  String get importCharacterReplace => 'Substituir existente';

  @override
  String get importCharacterKeepCopy => 'Importar como cópia';

  @override
  String get importCharacterMissingPacksTitle =>
      'Pacotes ausentes neste dispositivo';

  @override
  String importCharacterMissingPacksBody(String packs) {
    return 'Este personagem usa pacotes não instalados ($packs). Os itens não resolvidos ficarão marcados como \"Conteúdo ausente\".';
  }

  @override
  String importCharacterSuccess(String name) {
    return 'Personagem \"$name\" importado.';
  }

  @override
  String get sourcesExportMyContentTooltip =>
      'Exportar como pacote (.brompack.json)';

  @override
  String get sourcesExportMyContentTitle => 'Exportar Meu Conteúdo';

  @override
  String get sourcesExportMyContentNameLabel => 'Nome do pacote';

  @override
  String get sourcesExportMyContentIdLabel => 'ID do pacote (kebab-case)';

  @override
  String get sourcesExportMyContentVersionLabel => 'Versão';

  @override
  String get sourcesExportMyContentEmpty =>
      'Crie ao menos uma magia ou item personalizado antes de exportar.';

  @override
  String get homeBackupReminderTitle => 'Faça um backup dos seus dados';

  @override
  String get homeBackupReminderBody =>
      'Na Web, limpar os dados do navegador apaga fichas e conteúdos locais. Exporte um arquivo de backup para manter tudo seguro.';

  @override
  String get homeBackupReminderAction => 'Exportar backup';

  @override
  String get homeBackupReminderLater => 'Depois';

  @override
  String get aboutTitle => 'Sobre o Brom';

  @override
  String get aboutVersionLabel => 'Versão 0.7.0 · D&D 5e SRD 5.1';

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

  @override
  String get settingsAccountTile => 'Conta e sincronização (Supabase)';

  @override
  String get settingsAccountSignedOutSubtitle =>
      'Modo convidado/offline · dados apenas neste dispositivo';

  @override
  String settingsAccountSignedInSubtitle(String email) {
    return 'Conectado como $email';
  }

  @override
  String get homeAccountTooltip => 'Conta e sincronização na nuvem';

  @override
  String get accountTitle => 'Conta e Sincronização';

  @override
  String get accountSignInTab => 'Entrar';

  @override
  String get accountSignUpTab => 'Criar conta';

  @override
  String get accountEmailLabel => 'E-mail';

  @override
  String get accountPasswordLabel => 'Senha';

  @override
  String get accountPasswordHint => 'Mínimo de 6 caracteres';

  @override
  String get accountSignInAction => 'Entrar e sincronizar';

  @override
  String get accountSignUpAction => 'Criar conta';

  @override
  String get accountSignOutAction => 'Sair da conta';

  @override
  String get accountContinueOfflineAction => 'Continuar offline';

  @override
  String get accountGuestCardTitle => 'Modo offline ativo';

  @override
  String get accountGuestCardBody =>
      'Suas fichas, campanhas e memórias continuam salvas localmente. Entre com e-mail e senha para sincronizar com o Postgres na nuvem com isolamento por usuário (RLS).';

  @override
  String accountSignedInAs(String email) {
    return 'Conectado como $email';
  }

  @override
  String get accountConfirmEmailInfo =>
      'Conta criada! Confira seu e-mail para confirmar o cadastro antes de entrar.';

  @override
  String get accountSyncSectionTitle => 'Sincronização bidirecional';

  @override
  String get accountSyncNowAction => 'Sincronizar agora';

  @override
  String get accountSyncingLabel => 'Sincronizando dados...';

  @override
  String get accountLastSyncNever => 'Última sincronização: nunca realizada';

  @override
  String accountLastSyncAt(String date) {
    return 'Última sincronização: $date';
  }

  @override
  String accountSyncSuccessReport(int pushed, int pulled, int deleted) {
    return 'Sincronizado: $pushed enviado(s), $pulled recebido(s), $deleted removido(s).';
  }

  @override
  String get accountSyncUpToDate =>
      'Tudo em dia entre este dispositivo e a nuvem.';

  @override
  String accountSyncError(String error) {
    return 'Falha ao sincronizar: $error';
  }

  @override
  String get accountSecurityNote =>
      'Isolamento e privacidade: o acesso no Supabase é protegido por políticas RLS por usuário autenticado. Suas chaves de API de IA (BYOK) permanecem exclusivamente no dispositivo (nunca sobem para a nuvem).';

  @override
  String get accountValidationEmailRequired => 'Informe um e-mail válido.';

  @override
  String get accountValidationPasswordShort =>
      'A senha deve ter pelo menos 6 caracteres.';

  @override
  String get accountOfflineUnavailable =>
      'Sincronização em nuvem indisponível neste ambiente offline.';
}
