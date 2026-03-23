import 'package:flutter/material.dart';

class HistoricPage extends StatefulWidget {
  const HistoricPage({super.key, required this.historic});

  final List<String> historic;

  @override
  State<HistoricPage> createState() => _HistoricPageState();
}

class _HistoricPageState extends State<HistoricPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Botão APAGAR TUDO (só aparece se tiver histórico)
          if (widget.historic.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              tooltip: 'Limpar histórico',
              onPressed: () {
                // Pergunta de confirmação (opcional, mas recomendado)
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Limpar tudo?'),
                    content: const Text('Deseja apagar todo o histórico?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            widget.historic.clear(); // Limpa a lista
                          });
                          Navigator.pop(context); // Fecha o diálogo
                        },
                        child: const Text('Apagar'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: widget.historic.isEmpty
          ? const Center(
              child: Text(
                'Nenhum cálculo realizado',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: widget.historic.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 16,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(
                      widget.historic[index],
                      style: const TextStyle(fontSize: 16),
                    ),
                    // Botão APAGAR ITEM INDIVIDUAL
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          widget.historic.removeAt(
                            index,
                          ); // Remove o item específico
                        });
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
