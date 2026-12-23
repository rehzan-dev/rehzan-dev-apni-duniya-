import 'package:material_ui/material_ui.dart';
import '../data/demo_data.dart';
import 'event_detail_screen.dart';
class PkFlowScreen extends StatelessWidget{
 const PkFlowScreen({super.key});
 @override Widget build(BuildContext context)=>EventDetailScreen(event:eventCatalog.firstWhere((e)=>e.key=='pk_battle'));
}
