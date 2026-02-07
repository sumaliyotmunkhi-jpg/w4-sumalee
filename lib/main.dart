import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
// asyn คือการบอกว่าในฟังก์ชันนี้จะมีการใช้งานคำสั่งที่ใช้เวลานาน ซึ่งรอผลลัพธ์จาก await การโหลดไฟร์เบส
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ตรวจสอบให้แน่ใจว่า flutter พร้อมใช้งาน จำเป็นเมื่อใช้ async
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);// รอให้ไฟร์เบส ถูกเริ่มต้นเสร็จสิ้น โดยใช้การตั้งค่าที่เหมาะสมกับแฟลตฟอร์ม

  runApp(const MyApp());//เริ่มต้นแอป
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
      ),
      home: const MyHomePage(title: 'Add New Product Snack'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> { //เก็บสถานะของหน้า มายโฮมเพจ
  final _snackNameCtrl = TextEditingController(); // ตัวควบคุม เท็กส์ฟิลด์
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async { // ฟังก์ชันเพิ่มข้อมูลขนมลงไฟร์เบส ใช้อะซิงเพราะต้องการรอการบันทึกข้อมูล
    String _name = _snackNameCtrl.text; //ดึงค่าที่ผู้ใช้พิมพ์จากแต่ละ เท็กฟิลด์
    String _type = _snackTypeCtrl.text;
    String _price = _snackPriceCtrl.text;

    print("test111 : $_name | $_type | $_price");// แสดงค่าที่กรอกใน คอนโซล ไว้เช็กดีบัค

    try { // เริ่มจับข้อผิดพลาด
      await FirebaseFirestore.instance.collection("snacks").add({ //เพิ่มข้อมูลลงไฟร์เบส
        "snackName": _name,// บันทึกเป็นด็อกคิวเม้นใหม่ใน คอลเลคชั่น
        "snackPrice": _price,
        "snackType": _type,
      });

      _snackPriceCtrl.clear();//ล้างข้อความในช่องหลังบันทึกเสร็จ
      _snackTypeCtrl.clear();
      _snackNameCtrl.clear();
    } catch (e) {
      print("error : $e");// ถ้าเกิดเออเร่อจะแสดงข้อความในคอนโซล
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input Fields with Styling
            TextField(
              decoration: InputDecoration(
                labelText: "ชื่อขนม",
                prefixIcon: Icon(Icons.local_dining),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              controller: _snackNameCtrl,
            ),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: "ประเภทขนม",
                prefixIcon: Icon(Icons.category),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              controller: _snackTypeCtrl,
            ),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: "ราคา",
                prefixIcon: Icon(Icons.attach_money),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              controller: _snackPriceCtrl,
            ),
            SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 55, // กำหนดความสูง
              decoration: BoxDecoration(
                // สร้างสีไล่ระดับ
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.shade200,
                    Colors.orange.shade400,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30), // ความมน
              ),
              child: ElevatedButton(
                onPressed: addSnack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, // ต้องใสเพื่อให้เห็น Gradient
                  shadowColor: Colors.transparent, // ปิดเงาเดิม
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_as, color: Colors.brown),
                    SizedBox(width: 10),
                    Text(
                      "ยืนยันการบันทึก",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),

            // Display Snacks in Grid View
            Expanded(
              child: StreamBuilder( //ฟังข้อมุลแบบเรียลไทม์ ข้อมูลเปลี่ยนเป็นยูไอทันที
                stream: FirebaseFirestore.instance //ดึงข้อมุลจาก ไฟร์สโตร์ คอลเลคชั่น สแน็ค
                    .collection("snacks")
                    .snapshots(),//ฟังข้อมูลแบบสด
                builder: (context, snapshot) { // เอาข้อมูลจาก สตีม มาแสดงบนหน้าจอ
                  if (snapshot.connectionState == ConnectionState.waiting) { // เช็คว่าข้อมูลโหลดอยุ่หรือไม่
                    return Center(child: CircularProgressIndicator()); // ถ้าโหลดแสดงวงกลมโหลด
                  }
                  if (snapshot.hasError) { // เช็คเออเร่อ
                    return Center(child: Text(snapshot.error.toString())); //ถ้าเออเร่อให้แสดงข้อความ
                  }
                  //ดึงข้อมูลด็อกคิวเม้นทั้งหมดจากไฟร์สโตร์
                  final doc = snapshot.data!.docs; // ด็อก คือรายการข้อมูลทั้งหมดในนคอลเลคชั่น สแน็ค

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,//แสดงข้อมูลเป็นตาราง และสร้างไอเทมตามจำนวนข้อมูลที่มี
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: doc.length, //จำนวนไอเทมในกริดเท่ากับจำนวนข้อมูลจากไฟร์สโตร์
                    itemBuilder: (context, index) { //สร้างยูไอของแต่ละช่องตามอินเด็ก
                      final snacks = doc[index]; //ดึงด็อกคิวเม้นของสแน็คแต่ละตัว
                      final s = snacks.data(); // แปลงข้อมูลด็อกคิวเม้นเป็นแมพ ใช้เรียกค่าเช่น s['snackPrice']

                      return InkWell( // วิดเจทที่ทำให่้ของข้างในกดได้ รีเทินคือส่งวิดเจทนี้กลับไปแสดงที่หน้าจอ
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SnackDetailPage(snack: s), //ส่งข้อมูลขนมไปให้หน้าดีเทล
                            ),
                          );
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Center(
                              child: Text(
                                s["snackName"], //ดึงค่าชื่อขนมจากตัวแปรเอสมาแสดงเป็นข้อความ
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class SnackDetailPage extends StatelessWidget {
  final dynamic snack; // เปลี่ยนเป็น dynamic หรือ Map เพื่อความยืดหยุ่น

  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. เพิ่ม AppBar พร้อมปุ่มย้อนกลับ
      backgroundColor: Colors.grey[100], // พื้นหลังสีเทาอ่อน สบายตา
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black, // สีปุ่ม Back เป็นสีดำ
        title: const Text("รายละเอียดสินค้า", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView( // เผื่อหน้าจอเล็ก
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 2. ใช้ Card สร้างกรอบข้อมูล
              Card(
                elevation: 8, // เงาฟุ้งๆ ให้ดูลอย
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24), // มุมโค้งมน
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // ขนาด Card ยืดตามเนื้อหา
                    children: [
                      // 3. ส่วนรูปภาพ/ไอคอน (Placeholder)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.fastfood_rounded,
                          size: 80,
                          color: Colors.orange.shade400,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 4. ชื่อขนม (หัวข้อใหญ่)
                      Text(
                        snack['snackName'],
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      // 5. ประเภท (ตัวหนังสือสีจางลง)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "ประเภท: ${snack['snackType']}",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                      const Divider(height: 1, thickness: 1), // เส้นคั่น
                      const SizedBox(height: 30),

                      // 6. ราคา (เน้นสีและขนาดใหญ่)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end, // จัดให้ "บาท" อยู่ฐานเดียวกับตัวเลข
                        children: [
                          Text(
                            "${snack['snackPrice']}",
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade600,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 6.0),
                            child: Text(
                              "บาท",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 7. ปุ่มกด (Optional)
              SizedBox(
                width: 200,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  label: const Text(
                    "กลับหน้าหลัก",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold, // <--- เพิ่มตรงนี้ครับ
                      fontSize: 16, // (แนะนำ) เพิ่มขนาดนิดนึงจะสวยขึ้นครับ
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade400,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
