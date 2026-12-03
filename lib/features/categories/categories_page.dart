import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/labels.dart';
import '../../core/widgets/reveal.dart';
import '../../data/database.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.database});

  final AppDatabase database;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get _kind => _tabController.index == 0 ? 'expense' : 'income';

  Future<void> _showDialog({Category? category}) async {
    final controller = TextEditingController(text: category?.name ?? '');
    final kind = category?.kind ?? _kind;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          category == null
              ? 'Nouvelle catégorie (${Labels.categoryKinds[kind]})'
              : 'Renommer la catégorie',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final name = controller.text.trim();
    if (name.isEmpty) return;
    if (category == null) {
      await widget.database.addCategory(name: name, kind: kind, icon: 'other');
    } else {
      await widget.database.updateCategory(category.copyWith(name: name));
    }
  }

  Future<void> _delete(Category category) async {
    try {
      await widget.database.deleteCategory(category.id);
    } on StateError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catégories'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Dépenses'), Tab(text: 'Revenus')],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(),
        child: const Icon(LucideIcons.plus),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CategoryList(
            database: widget.database,
            kind: 'expense',
            onEdit: (category) => _showDialog(category: category),
            onDelete: _delete,
          ),
          _CategoryList(
            database: widget.database,
            kind: 'income',
            onEdit: (category) => _showDialog(category: category),
            onDelete: _delete,
          ),
        ],
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList({
    required this.database,
    required this.kind,
    required this.onEdit,
    required this.onDelete,
  });

  final AppDatabase database;
  final String kind;
  final ValueChanged<Category> onEdit;
  final ValueChanged<Category> onDelete;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Category>>(
      stream: database.watchCategories(kind: kind),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final categories = snapshot.data!;
        return ListView.separated(
          itemCount: categories.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final category = categories[index];
            return Reveal(
              index: index,
              child: ListTile(
                leading: Icon(Labels.categoryIcon(category.icon)),
                title: Text(category.name),
                subtitle:
                    category.isDefault ? const Text('Par défaut') : null,
                onTap: category.isDefault
                    ? null
                    : () => onEdit(category),
                trailing: category.isDefault
                    ? const Icon(LucideIcons.lock, size: 18)
                    : IconButton(
                        tooltip: 'Supprimer',
                        icon: const Icon(LucideIcons.trash2),
                        onPressed: () => onDelete(category),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
