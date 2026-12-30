import 'package:flutter/material.dart';

void main() => runApp(const MessengerUiApp());

class MessengerUiApp extends StatelessWidget {
  const MessengerUiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'پیام‌رسان',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2AABEE)), scaffoldBackgroundColor: const Color(0xFFF4F6F9)),
    home: const ChatsListScreen(),
  );
}

enum MessageStatus { sent, delivered, read }

class ChatMessage {
  final String text, time;
  final bool isMe;
  final MessageStatus status;
  const ChatMessage(this.text, this.isMe, this.time, [this.status = MessageStatus.read]);
}

class ChatThread {
  final String id, name, subtitle, lastMessage, time;
  final int unread;
  final bool online, pinned;
  final Color color;
  final List<ChatMessage> messages;
  const ChatThread({required this.id, required this.name, required this.subtitle, required this.lastMessage, required this.time, required this.color, required this.messages, this.unread = 0, this.online = false, this.pinned = false});
  ChatThread copyWith({String? lastMessage, String? time, int? unread, List<ChatMessage>? messages}) => ChatThread(id:id,name:name,subtitle:subtitle,lastMessage:lastMessage??this.lastMessage,time:time??this.time,color:color,messages:messages??this.messages,unread:unread??this.unread,online:online,pinned:pinned);
}

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});
  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  final search = TextEditingController();
  String query = '';
  final chats = <ChatThread>[
    ChatThread(id:'1',name:'آرش کریمی',subtitle:'آنلاین',lastMessage:'طراحی صفحه جدید خیلی تمیز درآمده!',time:'۱۰:۱۵',unread:2,online:true,pinned:true,color:const Color(0xFF2AABEE),messages:const [ChatMessage('سلام، کدهای رابط کاربری را دیدی؟',false,'۱۰:۱۲'),ChatMessage('بله، صفحه چت هم آماده است.',true,'۱۰:۱۴',MessageStatus.read),ChatMessage('طراحی صفحه جدید خیلی تمیز درآمده!',false,'۱۰:۱۵')]),
    ChatThread(id:'2',name:'تیم محصول و طراحی',subtitle:'۲۴ عضو، ۵ نفر آنلاین',lastMessage:'سارا: نسخه آزمایشی UI را بررسی کنید.',time:'۰۹:۴۰',unread:9,pinned:true,color:const Color(0xFF7C4DFF),messages:const [ChatMessage('جلسه هماهنگی ساعت ۱۷ برگزار می‌شود.',false,'۰۹:۲۰'),ChatMessage('سارا: نسخه آزمایشی UI را بررسی کنید.',false,'۰۹:۴۰')]),
    ChatThread(id:'3',name:'نگار رضایی',subtitle:'آخرین بازدید اخیراً',lastMessage:'ممنون بابت راهنمایی سریع.',time:'دیروز',color:const Color(0xFF00A884),messages:const [ChatMessage('فایل‌ها را فرستادم.',true,'دیروز'),ChatMessage('ممنون بابت راهنمایی سریع.',false,'دیروز')]),
    ChatThread(id:'4',name:'اخبار فناوری و توسعه',subtitle:'۱۲,۴۰۰ مشترک',lastMessage:'معرفی الگوهای جدید رابط کاربری موبایل',time:'دوشنبه',color:const Color(0xFFE67E22),messages:const [ChatMessage('معرفی الگوهای جدید رابط کاربری موبایل',false,'دوشنبه')]),
  ];

  @override
  void dispose() { search.dispose(); super.dispose(); }

  Future<void> openChat(int i) async {
    setState(() => chats[i] = chats[i].copyWith(unread:0));
    final result = await Navigator.push<ChatThread>(context, MaterialPageRoute(builder: (_) => ChatDetailScreen(chat:chats[i])));
    if (result != null && mounted) setState(() => chats[i] = result);
  }

  void notice(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));

  @override
  Widget build(BuildContext context) {
    final shown = chats.where((c) => c.name.contains(query) || c.lastMessage.contains(query)).toList();
    return Scaffold(
      appBar: AppBar(backgroundColor:const Color(0xFF2AABEE),foregroundColor:Colors.white,title:const Text('پیام‌رسان',style:TextStyle(fontWeight:FontWeight.bold)),actions:[IconButton(onPressed:()=>notice('اسکن QR در نسخه نمایشی فعال نیست.'),icon:const Icon(Icons.qr_code_scanner))],bottom:PreferredSize(preferredSize:const Size.fromHeight(62),child:Padding(padding:const EdgeInsets.fromLTRB(12,0,12,10),child:TextField(controller:search,onChanged:(v)=>setState(()=>query=v.trim()),decoration:InputDecoration(hintText:'جستجو در گفتگوها...',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,isDense:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none)))))),
      drawer:Drawer(child:ListView(padding:EdgeInsets.zero,children:[
        const UserAccountsDrawerHeader(decoration:BoxDecoration(color:Color(0xFF2AABEE)),currentAccountPicture:CircleAvatar(backgroundColor:Colors.white,child:Icon(Icons.person,size:36,color:Color(0xFF2AABEE))),accountName:Text('کاربر نمونه'),accountEmail:Text('+98 912 000 0000')),
        ListTile(leading:const Icon(Icons.group_outlined),title:const Text('گروه جدید'),onTap:(){Navigator.pop(context);notice('ساخت گروه در نسخه نمایشی فعال نیست.');}),
        ListTile(leading:const Icon(Icons.contacts_outlined),title:const Text('مخاطبین'),onTap:(){Navigator.pop(context);notice('مخاطبین نمایشی');}),
        ListTile(leading:const Icon(Icons.bookmark_border),title:const Text('پیام‌های ذخیره‌شده'),onTap:(){Navigator.pop(context);notice('هنوز پیامی ذخیره نشده است.');}),
        const Divider(),
        ListTile(leading:const Icon(Icons.settings_outlined),title:const Text('تنظیمات'),onTap:(){Navigator.pop(context);notice('تنظیمات در نسخه بعدی اضافه می‌شود.');}),
      ])),
      body:shown.isEmpty?const Center(child:Text('گفتگویی پیدا نشد')):ListView.separated(itemCount:shown.length,separatorBuilder:(_,__)=>const Divider(height:1,indent:76),itemBuilder:(context,i){
        final c=shown[i], real=chats.indexWhere((x)=>x.id==shown[i].id);
        return ListTile(tileColor:Colors.white,contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:6),onTap:()=>openChat(real),
          leading:Stack(children:[CircleAvatar(radius:26,backgroundColor:c.color,child:Text(c.name.characters.first,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold))),if(c.online)Positioned(right:1,bottom:1,child:Container(width:13,height:13,decoration:BoxDecoration(color:const Color(0xFF2ECC71),shape:BoxShape.circle,border:Border.all(color:Colors.white,width:2))))]),
          title:Row(children:[Expanded(child:Text(c.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w600))),Text(c.time,style:TextStyle(fontSize:12,color:c.unread>0?const Color(0xFF2AABEE):Colors.grey))]),
          subtitle:Row(children:[Expanded(child:Text(c.lastMessage,maxLines:1,overflow:TextOverflow.ellipsis)),if(c.unread>0)Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:const Color(0xFF2AABEE),borderRadius:BorderRadius.circular(12)),child:Text(c.unread.toString(),style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)))else if(c.pinned)const Icon(Icons.push_pin,size:16,color:Colors.grey)]));
      }),
      floatingActionButton:FloatingActionButton(onPressed:()=>notice('گفتگوی جدید در نسخه نمایشی فعال نیست.'),backgroundColor:const Color(0xFF2AABEE),foregroundColor:Colors.white,child:const Icon(Icons.edit)),
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  final ChatThread chat;
  const ChatDetailScreen({super.key,required this.chat});
  @override
  State<ChatDetailScreen> createState()=>_ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  late ChatThread current;
  final input=TextEditingController();
  final scroll=ScrollController();
  @override
  void initState(){super.initState();current=widget.chat;}
  @override
  void dispose(){input.dispose();scroll.dispose();super.dispose();}

  void send(){
    final value=input.text.trim(); if(value.isEmpty)return;
    final time=TimeOfDay.now().format(context);
    setState(()=>current=current.copyWith(messages:[...current.messages,ChatMessage(value,true,time,MessageStatus.sent)],lastMessage:value,time:time));
    input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_){if(scroll.hasClients)scroll.animateTo(scroll.position.maxScrollExtent+100,duration:const Duration(milliseconds:220),curve:Curves.easeOut);});
  }

  @override
  Widget build(BuildContext context)=>WillPopScope(
    onWillPop:()async{Navigator.pop(context,current);return false;},
    child:Scaffold(backgroundColor:const Color(0xFFF4F6F9),
      appBar:AppBar(backgroundColor:const Color(0xFF2AABEE),foregroundColor:Colors.white,titleSpacing:0,title:Row(children:[CircleAvatar(backgroundColor:widget.chat.color,child:Text(widget.chat.name.characters.first,style:const TextStyle(color:Colors.white))),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.chat.name,style:const TextStyle(fontSize:16,fontWeight:FontWeight.bold)),Text(widget.chat.subtitle,style:const TextStyle(fontSize:11))]))]),actions:[IconButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تماس در نسخه نمایشی فعال نیست.'))),icon:const Icon(Icons.call_outlined)),IconButton(onPressed:()=>showModalBottomSheet(context:context,builder:(_)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:const [ListTile(leading:Icon(Icons.search),title:Text('جستجو در گفتگو')),ListTile(leading:Icon(Icons.notifications_outlined),title:Text('اعلان‌ها')),ListTile(leading:Icon(Icons.person_outline),title:Text('مشاهده پروفایل'))]))),icon:const Icon(Icons.more_vert))]),
      body:Column(children:[
        Expanded(child:ListView.builder(controller:scroll,padding:const EdgeInsets.all(12),itemCount:current.messages.length,itemBuilder:(context,i){
          final m=current.messages[i];
          return Align(alignment:m.isMe?Alignment.centerRight:Alignment.centerLeft,child:Container(constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*.78),margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.fromLTRB(12,9,12,6),decoration:BoxDecoration(color:m.isMe?const Color(0xFFD9FDD3):Colors.white,borderRadius:BorderRadius.circular(15),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.04),blurRadius:5,offset:const Offset(0,2))]),child:Column(crossAxisAlignment:CrossAxisAlignment.end,children:[Text(m.text,textDirection:TextDirection.rtl,style:const TextStyle(fontSize:14.5,height:1.5)),const SizedBox(height:4),Row(mainAxisSize:MainAxisSize.min,children:[Text(m.time,style:TextStyle(fontSize:10,color:Colors.grey.shade600)),if(m.isMe)Icon(m.status==MessageStatus.sent?Icons.check:Icons.done_all,size:15,color:m.status==MessageStatus.read?const Color(0xFF2AABEE):Colors.grey)])]))); })),
        Container(padding:const EdgeInsets.fromLTRB(8,7,8,9),decoration:const BoxDecoration(color:Colors.white),child:SafeArea(top:false,child:Row(children:[IconButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('پیوست فایل در نسخه نمایشی فعال نیست.'))),icon:const Icon(Icons.attach_file,color:Color(0xFF2AABEE))),Expanded(child:TextField(controller:input,textDirection:TextDirection.rtl,minLines:1,maxLines:5,decoration:InputDecoration(hintText:'پیام خود را بنویسید...',filled:true,fillColor:const Color(0xFFF1F3F5),contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:11),border:OutlineInputBorder(borderRadius:BorderRadius.circular(25),borderSide:BorderSide.none)))),const SizedBox(width:6),CircleAvatar(backgroundColor:const Color(0xFF2AABEE),child:IconButton(onPressed:send,icon:const Icon(Icons.send_rounded,color:Colors.white,size:20)))]))),
      ]),
    ),
  );
}
