import 'package:material_ui/material_ui.dart';

import 'data/services/local_storage_service.dart';
import 'ui/core/theme.dart';
import 'ui/features/store/store_view_model.dart';
import 'ui/features/store/views/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = LocalStorageService();
  final viewModel = StoreViewModel(storageService: storageService);
  await viewModel.init();
  runApp(ShopEaseApp(viewModel: viewModel));
}

class ShopEaseApp extends StatelessWidget {
  const ShopEaseApp({
    super.key,
    required this.viewModel,
  });

  final StoreViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopEase',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: MainShell(viewModel: viewModel),
    );
  }
}
