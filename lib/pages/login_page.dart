import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void login() {
    if (_formKey.currentState!.validate()) {
      String email = emailController.text;
      String password = passwordController.text;

      // 🔐 DATA LOGIN (dummy)
      const correctEmail = "admin@gmail.com";
      const correctPassword = "123456";

      if (email == correctEmail && password == correctPassword) {
        // ✅ BERHASIL → ke dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashboardPage(username: email)),
        );
      } else {
        // ❌ GAGAL → tampilkan error
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email atau password salah"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔵 HEADER
          Container(
            height: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.teal, Colors.blue]),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(150),
                bottomRight: Radius.circular(150),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // LOGO + TITLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.account_balance_wallet,
                          color: Colors.orange,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        "KeuanganKU",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // CARD
                  Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(blurRadius: 10, color: Colors.grey.shade300),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Selamat Datang Kembali",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text("Masuk ke akun anda"),

                          const SizedBox(height: 20),

                          // 🔘 INSTAGRAM
                          Container(
                            width: double.infinity,
                            height: 45,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.purple, Colors.orange],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Text(
                                "Masuk dengan Instagram",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // 🔘 FACEBOOK
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              minimumSize: const Size(double.infinity, 45),
                            ),
                            onPressed: () {},
                            child: const Text("Masuk dengan Facebook"),
                          ),

                          const SizedBox(height: 10),

                          // 🔘 EMAIL
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                              minimumSize: const Size(double.infinity, 45),
                            ),
                            onPressed: () {},
                            child: const Text("Lanjut Dengan Email"),
                          ),

                          const SizedBox(height: 20),
                          const Center(child: Text("Atau")),

                          const SizedBox(height: 20),

                          // EMAIL
                          const Text("Email"),
                          TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              hintText: "contoh@gmail.com",
                              filled: true,
                              fillColor: Colors.grey.shade200,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Email wajib diisi";
                              }
                              if (!value.contains("@")) {
                                return "Format email salah";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 15),

                          // PASSWORD
                          const Text("Password"),
                          TextFormField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: "Masukkan Password",
                              filled: true,
                              fillColor: Colors.grey.shade200,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Password wajib diisi";
                              }
                              if (value.length < 6) {
                                return "Minimal 6 karakter";
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // 🔘 MASUK
                          custombutton(
                            text: "Masuk",
                            gradient: const [Colors.green, Colors.teal],
                            onPressed: login,
                          ),

                          const SizedBox(height: 10),

                          const Center(
                            child: Text("Belum punya akun? Daftar sekarang"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
