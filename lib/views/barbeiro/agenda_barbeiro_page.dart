import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../viewmodels/barbeiro_viewmodel.dart';

class AgendaBarbeiroPage extends StatefulWidget {
  final String barbeiroId;

  const AgendaBarbeiroPage({super.key, this.barbeiroId = '1'});

  @override
  State<AgendaBarbeiroPage> createState() => _AgendaBarbeiroPageState();
}

class _AgendaBarbeiroPageState extends State<AgendaBarbeiroPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BarbeiroViewModel>().carregarAgenda(widget.barbeiroId);
    });
  }

  Future<void> _selecionarData(BarbeiroViewModel vm) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: vm.dataSelecionada,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (escolhida != null) {
      await vm.carregarAgenda(widget.barbeiroId, data: escolhida);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BarbeiroViewModel>();
    final dataFormatada =
        '${vm.dataSelecionada.day.toString().padLeft(2, '0')}/${vm.dataSelecionada.month.toString().padLeft(2, '0')}/${vm.dataSelecionada.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda do Barbeiro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.storefront),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.gestaoCatalogo),
            tooltip: 'Gestão de Catálogo',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selecionarData(vm),
            tooltip: 'Selecionar data',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Data: $dataFormatada',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: () => vm.carregarAgenda(widget.barbeiroId),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.erro != null
                ? Center(child: Text(vm.erro!))
                : vm.agendaDoDia.isEmpty
                ? const Center(
                    child: Text('Nenhum agendamento para esta data.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: vm.agendaDoDia.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final item = vm.agendaDoDia[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(item['horario'] ?? '--'),
                          ),
                          title: Text(item['clienteNome'] ?? 'Cliente'),
                          subtitle: Text(item['servicoNome'] ?? 'Serviço'),
                          trailing: Chip(
                            label: Text(item['status'] ?? 'Agendado'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}