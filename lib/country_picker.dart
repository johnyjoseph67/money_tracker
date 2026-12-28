import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'currency.dart';
import 'theme.dart';

/// Bottom sheet with a search box and the list of countries. Pops with the chosen [Country].
class CountryPicker extends StatefulWidget {
  const CountryPicker({super.key});
  @override
  State<CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<CountryPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final selected = context.read<AppState>().country;
    final q = query.trim().toLowerCase();
    final list = (countries.where((c) => q.isEmpty || c.name.toLowerCase().contains(q) || c.currency.toLowerCase().contains(q)).toList())
      ..sort((a, b) => a.name.compareTo(b.name));
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              const Expanded(child: Text('Select country', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: C.navy))),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Search country or currency',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: C.paper,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No match', style: TextStyle(color: C.slate)))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final c = list[i];
                      final on = c.iso == selected.iso;
                      return ListTile(
                        leading: Text(c.flag, style: const TextStyle(fontSize: 26)),
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600, color: C.navy)),
                        subtitle: Text(c.currency),
                        trailing: on ? const Icon(Icons.check_circle_rounded, color: C.teal) : null,
                        selected: on,
                        selectedTileColor: C.chip,
                        onTap: () => Navigator.pop(context, c),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
