/// Metadata-only catalog of well-known D&D 5e (2014) sourcebooks (RF-FON-003).
/// Contains zero copyrighted text or rules; used solely to show import status.
class KnownSourceMeta {
  const KnownSourceMeta({
    required this.catalogId,
    required this.code,
    required this.namePtBr,
    required this.year,
  });

  final String catalogId;
  final String code;
  final String namePtBr;
  final int year;
}

const List<KnownSourceMeta> knownSourcesCatalog = [
  KnownSourceMeta(
    catalogId: 'phb-2014',
    code: 'PHB',
    namePtBr: 'Livro do Jogador',
    year: 2014,
  ),
  KnownSourceMeta(
    catalogId: 'dmg-2014',
    code: 'DMG',
    namePtBr: 'Guia do Mestre',
    year: 2014,
  ),
  KnownSourceMeta(
    catalogId: 'mm-2014',
    code: 'MM',
    namePtBr: 'Manual dos Monstros',
    year: 2014,
  ),
  KnownSourceMeta(
    catalogId: 'scag-2015',
    code: 'SCAG',
    namePtBr: 'Guia do Aventureiro para a Costa da Espada',
    year: 2015,
  ),
  KnownSourceMeta(
    catalogId: 'vgm-2016',
    code: 'VGM',
    namePtBr: 'Guia de Volo para Monstros',
    year: 2016,
  ),
  KnownSourceMeta(
    catalogId: 'xge-2017',
    code: 'XGE',
    namePtBr: 'Guia de Xanathar para Todas as Coisas',
    year: 2017,
  ),
  KnownSourceMeta(
    catalogId: 'mtf-2018',
    code: 'MTF',
    namePtBr: 'Tomo de Inimigos de Mordenkainen',
    year: 2018,
  ),
  KnownSourceMeta(
    catalogId: 'tce-2020',
    code: 'TCE',
    namePtBr: 'Caldeirão de Tasha de Tudo Mais',
    year: 2020,
  ),
  KnownSourceMeta(
    catalogId: 'ftd-2021',
    code: 'FTD',
    namePtBr: 'Tesouro dos Dragões de Fizban',
    year: 2021,
  ),
  KnownSourceMeta(
    catalogId: 'mpmm-2022',
    code: 'MPMM',
    namePtBr: 'Monstros do Multiverso',
    year: 2022,
  ),
];
