import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

const cream=Color(0xFFF8F3E9), ivory=Color(0xFFFFFDF8), coffee=Color(0xFF493C35);
final uid=const Uuid();
Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); await DB.i.init(); runApp(const Cozycore()); }

class DB {
 DB._(); static final i=DB._(); late Database db;
 Future<void> init() async { final d=await getApplicationDocumentsDirectory(); db=await openDatabase(p.join(d.path,'cozycore.db'),version:1,onCreate:(db,v) async {
  await db.execute('CREATE TABLE notes(id TEXT PRIMARY KEY,title TEXT,body TEXT,category TEXT,pinned INTEGER,archived INTEGER,updated TEXT)');
  await db.execute('CREATE TABLE tasks(id TEXT PRIMARY KEY,title TEXT,done INTEGER)');
  await db.execute('CREATE TABLE docs(id TEXT PRIMARY KEY,name TEXT,path TEXT)');
  await db.execute('CREATE TABLE photos(id TEXT PRIMARY KEY,path TEXT,caption TEXT,added TEXT)');
 }); }
 Future<List<Map<String,Object?>>> all(String t,{String? where,List<Object?>? args,String order='rowid DESC'})=>db.query(t,where:where,whereArgs:args,orderBy:order);
 Future<void> put(String t,Map<String,Object?> v) async { await db.insert(t,v,conflictAlgorithm:ConflictAlgorithm.replace); }
 Future<void> del(String t,String id) async { await db.delete(t,where:'id=?',whereArgs:[id]); }
}

class Cozycore extends StatefulWidget { const Cozycore({super.key}); @override State<Cozycore> createState()=>_AppState(); }
class _AppState extends State<Cozycore>{
 String palette='Cozy Cream',density='Balanced'; ThemeMode mode=ThemeMode.system;
 @override void initState(){super.initState();load();}
 Future<void> load()async{final s=await SharedPreferences.getInstance();if(mounted)setState((){palette=s.getString('palette')??palette;density=s.getString('density')??density;mode=ThemeMode.values[s.getInt('mode')??2];});}
 Future<void> save(String k,Object v)async{final s=await SharedPreferences.getInstance();if(v is String)await s.setString(k,v);if(v is int)await s.setInt(k,v);}
 Color get seed=>switch(palette){'Strawberry Milk'=>const Color(0xFFD98F9C),'Lavender Dream'=>const Color(0xFFAAA0CE),'Matcha Garden'=>const Color(0xFF91A986),'Vanilla Sky'=>const Color(0xFF91B9D0),'Chocolate Café'=>const Color(0xFF98745C),'Rosewater'=>const Color(0xFFC88E9B),'Midnight Bloom'=>const Color(0xFF8D82B7),'Vintage Paper'=>const Color(0xFFAD916B),_=>const Color(0xFFC89D88)};
 @override Widget build(BuildContext context){final light=ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:seed,surface:ivory),scaffoldBackgroundColor:cream,appBarTheme:const AppBarTheme(backgroundColor:cream,foregroundColor:coffee,elevation:0));return MaterialApp(title:'Cozycore',debugShowCheckedModeBanner:false,theme:light,darkTheme:ThemeData.dark(useMaterial3:true).copyWith(colorScheme:ColorScheme.fromSeed(seedColor:seed,brightness:Brightness.dark)),themeMode:mode,home:Home(palette:palette,density:density,onPalette:(v){setState(()=>palette=v);save('palette',v);},onDensity:(v){setState(()=>density=v);save('density',v);},onMode:(v){setState(()=>mode=v);save('mode',v.index);}));}
}

class Home extends StatefulWidget { const Home({super.key,required this.palette,required this.density,required this.onPalette,required this.onDensity,required this.onMode}); final String palette,density; final ValueChanged<String> onPalette,onDensity; final ValueChanged<ThemeMode> onMode; @override State<Home> createState()=>_HomeState(); }
class _HomeState extends State<Home> {
  int tab = 0;
  final names = ['Aesthetics', 'Loveberry', 'Tinycrafts', 'Moonstars', 'Windowo'];
  final icons = [Icons.edit_note, Icons.menu_book, Icons.extension, Icons.photo_library, Icons.window];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const NotesPage(),
      const LibraryPage(),
      const CraftsPage(),
      const MemoriesPage(),
      SettingsPage(
        palette: widget.palette,
        density: widget.density,
        onPalette: widget.onPalette,
        onDensity: widget.onDensity,
        onMode: widget.onMode,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Icon(Icons.home_work_rounded, size: 34, color: coffee),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cozycore', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        Text(DateFormat('EEEE, d MMMM').format(DateTime.now())),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => setState(() => tab = 4), icon: const Icon(Icons.tune)),
                ],
              ),
            ),
            Expanded(child: IndexedStack(index: tab, children: pages)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 18)],
                ),
                child: Row(
                  children: List.generate(5, (i) => Expanded(
                    child: InkWell(
                      onTap: () => setState(() => tab = i),
                      borderRadius: BorderRadius.circular(22),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tab == i ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icons[i]),
                            if (tab == i) Text(names[i], style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
}

class NotesPage extends StatefulWidget{const NotesPage({super.key});@override State<NotesPage> createState()=>_NotesState();}
class _NotesState extends State<NotesPage>{List<Map<String,Object?>> notes=[],tasks=[];String query='';@override void initState(){super.initState();load();}Future<void>load()async{final n=await DB.i.all('notes',where:'archived=0',order:'pinned DESC,updated DESC');final t=await DB.i.all('tasks',where:'done=0');if(mounted)setState((){notes=n;tasks=t;});}
Future<void> edit([Map<String, Object?>? old]) async {
  final title = TextEditingController(text: old?['title'] as String? ?? '');
  final body = TextEditingController(text: old?['body'] as String? ?? '');
  String category = old?['category'] as String? ?? 'Personal';
  const cats = ['Personal', 'Journal', 'Ideas', 'Stories', 'Work', 'Study', 'Reminders', 'To-do', 'Important', 'Uncategorised'];

  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setDialogState) => AlertDialog(
        title: Text(old == null ? 'New note' : 'Edit note'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  items: cats.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (v) => setDialogState(() => category = v ?? category),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: body,
                  minLines: 7,
                  maxLines: 14,
                  decoration: const InputDecoration(
                    labelText: 'Write anything…',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
        ],
      ),
    ),
  );

  if (ok == true && title.text.trim().isNotEmpty) {
    await DB.i.put('notes', {
      'id': old?['id'] ?? uid.v4(),
      'title': title.text.trim(),
      'body': body.text,
      'category': category,
      'pinned': old?['pinned'] ?? 0,
      'archived': 0,
      'updated': DateTime.now().toIso8601String(),
    });
    await load();
  }
}
Future<void> addTask()async{final c=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:const Text('Add a task'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'What needs doing?')),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Add'))]));if(ok==true&&c.text.trim().isNotEmpty){await DB.i.put('tasks',{'id':uid.v4(),'title':c.text.trim(),'done':0});await load();}}
@override Widget build(BuildContext context){final shown=notes.where((n)=>(n['title'].toString()+' '+n['body'].toString()).toLowerCase().contains(query.toLowerCase())).toList();return ListView(padding:const EdgeInsets.all(20),children:[Text('Your little corner',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const Text('A soft place for everything on your mind.'),const SizedBox(height:16),Row(children:[Expanded(child:FilledButton.icon(onPressed:()=>edit(),icon:const Icon(Icons.add),label:const Text('New note'))),const SizedBox(width:8),OutlinedButton.icon(onPressed:addTask,icon:const Icon(Icons.check),label:const Text('Task'))]),const SizedBox(height:14),TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search notes',filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(18)),borderSide:BorderSide.none))),const SizedBox(height:14),Text('Your notes',style:Theme.of(context).textTheme.titleLarge),if(shown.isEmpty)const Empty(icon:Icons.edit_note,title:'Your page is waiting',sub:'Create your first note.'),...shown.map((n)=>Card(child:ListTile(leading:const Icon(Icons.sticky_note_2_outlined),title:Text(n['title'] as String),subtitle:Text(n['category'].toString()+' • '+n['body'].toString(),maxLines:2,overflow:TextOverflow.ellipsis),onTap:()=>edit(n),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='pin')n['pinned']=n['pinned']==1?0:1;if(v=='archive')n['archived']=1;if(v=='delete'){await DB.i.del('notes',n['id'] as String);}else{await DB.i.put('notes',n);}await load();},itemBuilder:(_)=>[const PopupMenuItem(value:'pin',child:Text('Pin / unpin')),const PopupMenuItem(value:'archive',child:Text('Archive')),const PopupMenuItem(value:'delete',child:Text('Delete'))])))),const SizedBox(height:15),Text('Little plans',style:Theme.of(context).textTheme.titleLarge),...tasks.map((t)=>CheckboxListTile(value:false,title:Text(t['title'] as String),onChanged:(_)async{t['done']=1;await DB.i.put('tasks',t);await load();},secondary:IconButton(onPressed:()async{await DB.i.del('tasks',t['id'] as String);await load();},icon:const Icon(Icons.close))))]);}
}

class LibraryPage extends StatefulWidget{const LibraryPage({super.key});@override State<LibraryPage> createState()=>_LibraryState();}
class _LibraryState extends State<LibraryPage>{List<Map<String,Object?>> docs=[];@override void initState(){super.initState();load();}Future<void>load()async{final d=await DB.i.all('docs');if(mounted)setState(()=>docs=d);}Future<void>add()async{final f=await FilePicker.platform.pickFiles();if(f==null||f.files.single.path==null)return;final root=await getApplicationDocumentsDirectory();final target=File(p.join(root.path,'library',uid.v4()+'_'+p.basename(f.files.single.path!)));await target.parent.create(recursive:true);await File(f.files.single.path!).copy(target.path);await DB.i.put('docs',{'id':uid.v4(),'name':f.files.single.name,'path':target.path});await load();}@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Text('Loveberry Room',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const Text('Keep your reading treasures close.'),const SizedBox(height:16),FilledButton.icon(onPressed:add,icon:const Icon(Icons.upload_file),label:const Text('Import document')),if(docs.isEmpty)const Empty(icon:Icons.menu_book,title:'Your bookshelf is waiting',sub:'Choose a document to add a private copy.'),...docs.map((d)=>Card(child:ListTile(leading:const Icon(Icons.menu_book),title:Text(d['name'] as String),subtitle:const Text('Stored in app documents'),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await File(d['path'] as String).delete();await DB.i.del('docs',d['id'] as String);await load();}))))]);}

class CraftsPage extends StatefulWidget{const CraftsPage({super.key});@override State<CraftsPage> createState()=>_CraftsState();}
class _CraftsState extends State<CraftsPage>{List<Map<String,Object?>> notes=[];List<String> statements=[];int step=0;bool playing=false;@override void initState(){super.initState();load();}Future<void>load()async{final n=await DB.i.all('notes',where:'archived=0');if(mounted)setState(()=>notes=n);}void start(Map<String,Object?> n){statements=(n['body'] as String).split(RegExp(r'[.!?\n]+')).map((s)=>s.trim()).where((s)=>s.split(' ').length>=5).take(10).toList();setState((){step=0;playing=statements.isNotEmpty;});}void next(){setState(()=>step++);if(step>=statements.length)setState(()=>playing=false);}@override Widget build(BuildContext context){if(playing)return Padding(padding:const EdgeInsets.all(22),child:Column(children:[Text('Quick revision',style:Theme.of(context).textTheme.headlineMedium),LinearProgressIndicator(value:(step+1)/statements.length),const SizedBox(height:24),Card(child:Padding(padding:const EdgeInsets.all(24),child:Text(statements[step],style:Theme.of(context).textTheme.titleLarge))),const Text('Read and review this statement.'),const Spacer(),FilledButton(onPressed:next,child:Text(step==statements.length-1?'Finish':'Next'))]));return ListView(padding:const EdgeInsets.all(20),children:[Text('Tinycrafts',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const Text('Revision sessions from your own notes.'),const SizedBox(height:15),if(notes.isEmpty)const Empty(icon:Icons.extension,title:'Add a note first',sub:'Your writing becomes your revision material.'),...notes.where((n)=>(n['body'] as String).split(RegExp(r'[.!?\n]+')).any((s)=>s.trim().split(' ').length>=5)).map((n)=>Card(child:ListTile(title:Text(n['title'] as String),subtitle:const Text('Start a statement review'),trailing:const Icon(Icons.play_arrow),onTap:()=>start(n))))]);}}

class MemoriesPage extends StatefulWidget{const MemoriesPage({super.key});@override State<MemoriesPage> createState()=>_MemoriesState();}
class _MemoriesState extends State<MemoriesPage>{List<Map<String,Object?>> photos=[];@override void initState(){super.initState();load();}Future<void>load()async{final x=await DB.i.all('photos');if(mounted)setState(()=>photos=x);}Future<void>add()async{final f=await ImagePicker().pickImage(source:ImageSource.gallery);if(f==null)return;final root=await getApplicationDocumentsDirectory();final target=File(p.join(root.path,'memories',uid.v4()+p.extension(f.path)));await target.parent.create(recursive:true);await File(f.path).copy(target.path);await DB.i.put('photos',{'id':uid.v4(),'path':target.path,'caption':'','added':DateTime.now().toIso8601String()});await load();}Future<void>caption(Map<String,Object?> v)async{final c=TextEditingController(text:v['caption'] as String? ?? '');final ok=await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:const Text('Memory caption'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'Write a little story…')),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Save'))]));if(ok==true){v['caption']=c.text;await DB.i.put('photos',v);await load();}}@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Text('Moonstars',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const Text('Little moments worth keeping.'),const SizedBox(height:16),FilledButton.icon(onPressed:add,icon:const Icon(Icons.add_photo_alternate),label:const Text('Add a memory')),if(photos.isEmpty)const Empty(icon:Icons.photo_library,title:'Your memory box is empty',sub:'Choose a photo from your gallery.'),GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10),itemCount:photos.length,itemBuilder:(c,i){final v=photos[i];return GestureDetector(onTap:()=>caption(v),child:ClipRRect(borderRadius:BorderRadius.circular(18),child:Stack(fit:StackFit.expand,children:[Image.file(File(v['path'] as String),fit:BoxFit.cover),Align(alignment:Alignment.bottomCenter,child:Container(width:double.infinity,color:Colors.black54,padding:const EdgeInsets.all(8),child:Text((v['caption'] as String).isEmpty?DateFormat('d MMM yyyy').format(DateTime.parse(v['added'] as String)):v['caption'] as String,style:const TextStyle(color:Colors.white),maxLines:2,overflow:TextOverflow.ellipsis)))])));})]);}

class SettingsPage extends StatelessWidget{const SettingsPage({super.key,required this.palette,required this.density,required this.onPalette,required this.onDensity,required this.onMode});final String palette,density;final ValueChanged<String> onPalette,onDensity;final ValueChanged<ThemeMode> onMode;@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Text('Windowo',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),const Text('Your room, your rules.'),const SizedBox(height:16),Text('Theme studio',style:Theme.of(context).textTheme.titleLarge),Wrap(spacing:7,children:['Cozy Cream','Strawberry Milk','Lavender Dream','Matcha Garden','Vanilla Sky','Chocolate Café','Rosewater','Midnight Bloom','Vintage Paper'].map((v)=>ChoiceChip(label:Text(v),selected:palette==v,onSelected:(_)=>onPalette(v))).toList()),const SizedBox(height:18),Text('Appearance',style:Theme.of(context).textTheme.titleLarge),Wrap(spacing:7,children:[ChoiceChip(label:const Text('Light'),selected:Theme.of(context).brightness==Brightness.light,onSelected:(_)=>onMode(ThemeMode.light)),ChoiceChip(label:const Text('Dark'),selected:Theme.of(context).brightness==Brightness.dark,onSelected:(_)=>onMode(ThemeMode.dark)),ChoiceChip(label:const Text('System'),selected:false,onSelected:(_)=>onMode(ThemeMode.system))]),const SizedBox(height:18),Text('Layout density',style:Theme.of(context).textTheme.titleLarge),Wrap(spacing:7,children:['Compact','Balanced','Special'].map((v)=>ChoiceChip(label:Text(v),selected:density==v,onSelected:(_)=>onDensity(v))).toList()),const ListTile(leading:Icon(Icons.lock_outline),title:Text('Local-first privacy'),subtitle:Text('Your data stays in app storage on this device. Back up before uninstalling.')),const Center(child:Text('Made with love by Rahul Shah ❤️'))]);}

class Empty extends StatelessWidget{const Empty({super.key,required this.icon,required this.title,required this.sub});final IconData icon;final String title,sub;@override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(22),child:Column(children:[Icon(icon,size:34,color:Theme.of(context).colorScheme.primary),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),Text(sub,textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodySmall)])));}
