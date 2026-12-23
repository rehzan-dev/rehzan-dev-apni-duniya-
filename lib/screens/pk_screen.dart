import 'package:material_ui/material_ui.dart';
import '../data/demo_data.dart';
import 'event_detail_screen.dart';
class PkScreen extends StatelessWidget{
 const PkScreen({super.key});
 @override Widget build(BuildContext context)=>EventDetailScreen(event:eventCatalog.firstWhere((e)=>e.key=='pk_battle'));
}
