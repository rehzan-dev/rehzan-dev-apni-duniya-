import 'package:material_ui/material_ui.dart';
import '../widgets/common.dart';
class GamesEntryScreen extends StatelessWidget {
 const GamesEntryScreen({super.key});
 @override Widget build(BuildContext context)=>GradientScaffold(title:'Room Games',body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[ClipRRect(borderRadius:BorderRadius.circular(26),child:Image.asset('assets/generated/regal_03.webp',width:126)),const SizedBox(height:18),const Text('No games are available yet.') ])));
}
