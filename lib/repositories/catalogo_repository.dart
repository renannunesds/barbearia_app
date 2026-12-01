import '../core/cache_service.dart';
import '../models/produto.dart';
import '../models/servico.dart';
import '../services/produto_service.dart';
import '../services/servico_service.dart';

class CatalogoRepository {
  static const _cacheKeyServicos = 'lista_servicos';
  static const _cacheKeyProdutos = 'lista_produtos';

  final ServicoService _servicoService;
  final ProdutoService _produtoService;
  final CacheService _cache;

  CatalogoRepository({
    ServicoService? servicoService,
    ProdutoService? produtoService,
    CacheService? cache,
  })  : _servicoService = servicoService ?? ServicoService(),
        _produtoService = produtoService ?? ProdutoService(),
        _cache = cache ?? CacheService();

  // --- SERVIÇOS ---

  Future<List<Servico>> listarServicos({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _cache.get<List<Servico>>(_cacheKeyServicos);
      if (cached != null) return cached;
    }

    final servicos = await _servicoService.listarServicos();
    _cache.set<List<Servico>>(_cacheKeyServicos, servicos);
    return servicos;
  }

  Future<Servico> salvarServico(Servico servico) async {
    final resultado = servico.id.isEmpty
        ? await _servicoService.criarServico(servico)
        : await _servicoService.atualizarServico(servico);
    _cache.invalidate(_cacheKeyServicos);
    return resultado;
  }

  Future<void> removerServico(String id) async {
    await _servicoService.deletarServico(id);
    _cache.invalidate(_cacheKeyServicos);
  }

  // --- PRODUTOS ---

  Future<List<Produto>> listarProdutos({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _cache.get<List<Produto>>(_cacheKeyProdutos);
      if (cached != null) return cached;
    }

    final produtos = await _produtoService.listarProdutos();
    _cache.set<List<Produto>>(_cacheKeyProdutos, produtos);
    return produtos;
  }

  Future<Produto> salvarProduto(Produto produto) async {
    final resultado = produto.id.isEmpty
        ? await _produtoService.criarProduto(produto)
        : await _produtoService.atualizarProduto(produto);
    _cache.invalidate(_cacheKeyProdutos);
    return resultado;
  }

  Future<void> removerProduto(String id) async {
    await _produtoService.deletarProduto(id);
    _cache.invalidate(_cacheKeyProdutos);
  }
}