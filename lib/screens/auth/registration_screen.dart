import 'package:flutter/material.dart';
import '../../core/widgets/custom_input_decoration.dart';

import 'package:provider/provider.dart';
import 'package:garagepro/providers/auth_provider.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => RegistrationScreenState();
}

class RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _termsFieldKey = GlobalKey<FormFieldState<bool>>();

  bool _isTermsAccepted = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  bool _isSubmitted = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() => _isSubmitted = true);

    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AppAuthProvider>();
    final success = await authProvider.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      // Закриваємо екран реєстрації, щоб відкрився AuthGate -> MainScreen
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
				automaticallyImplyLeading: false,
				
				backgroundColor: Colors.transparent,

        title: Row(
          children: [

            Image.asset(
              'assets/images/Logo.png',
              width: 32,
              height: 32
            ),
            
            const SizedBox(width: 8),

            const Text('GaragePro',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold
              )
            ),
          ],
        ),

				flexibleSpace: Container(
					decoration: BoxDecoration(
						color: Colors.white,
						boxShadow: [
							BoxShadow(
								color: Color.fromARGB(4, 0, 0, 0),
								offset: const Offset(0, 1),
								blurRadius: 8,
								spreadRadius: 0,
							),		
						]			
					)
				),
      ),
      
			backgroundColor: const Color.fromARGB(255, 247, 249, 252),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            
          child: Column(
            children: [

              Image.asset(
                'assets/images/registration.png',
                width: 68,
                height: 68
              ),

              const SizedBox(height: 12),

              const Text(
                'Create Account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const Text(
                'Join GaragePro to track maintenance, log service costs & manage your fleet',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                  color: Color(0xFF43474C),
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                
                decoration: BoxDecoration(
                  color: Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromARGB(5, 0, 0, 0),
                      offset: const Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                      
                    const Text(
                      'Full Name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF43474C),
                      ),
                    ),

                    const SizedBox(height: 6),

                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: EnterInputDecorations.standard(
                        hintText: "e. g. Kostiantyn Kann",
                        icon: Icons.person_outline_rounded,
                      ),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if (!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return "Enter name";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Email Address',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF43474C),
                      ),
                    ),

                    const SizedBox(height: 6),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: EnterInputDecorations.standard(
                        hintText: 'example@driver.com',
                        icon: Icons.email_outlined,
                      ),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if (!_isSubmitted) return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter eMail';
                        }
                        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Unsupported eMail format';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF43474C),
                          ),
                        ),

                        const Text(
                          '8+ characters',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF74777D),
                          ),
                        ),
                      ],
                    ),
                    

                    const SizedBox(height: 6),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: EnterInputDecorations.standard(
                        hintText: '••••••••••••••••',
                        icon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: const Color(0xFF64748B),
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if (!_isSubmitted) return null;
                        if (value == null || value.isEmpty) {
                          return 'Enter password';
                        }
                        if (value.length < 8) {
                          return 'Password should be at least 8 symbols';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Confirm Password',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF43474C),
                      ),
                    ),

                    const SizedBox(height: 6),

                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      decoration: EnterInputDecorations.standard(
                        hintText: '••••••••••••••••',
                        icon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: const Color(0xFF64748B),
                            size: 20,
                          ),
                          onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                        ),
                      ),
                      onChanged: (text) {
                        if (_isSubmitted) {
                          setState(() => _isSubmitted = false);
                        }
                      },
                      validator: (value) {
                        if (!_isSubmitted) return null;
                        if (value == null || value.isEmpty) {
                          return 'Repeat password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords dont match';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    FormField<bool>(
                      key: _termsFieldKey,
                      initialValue: _isTermsAccepted,
                      validator: (value) {
                        if (!_isSubmitted) return null;
                        if (!_isTermsAccepted) {
                          return 'You need to agree to continue';
                        }
                        return null;
                      },
                      builder: (FormFieldState<bool> state) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                setState(() {
                                  _isTermsAccepted = !_isTermsAccepted;
                                });
                                state.didChange(_isTermsAccepted);
                                if (_isTermsAccepted && state.hasError) {
                                  state.reset();
                                }
                              },
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: _isTermsAccepted,
                                    activeColor: const Color(0xFF0F2439),
                                    side: BorderSide(
                                      color: state.hasError ? Colors.red.shade800 : const Color(0xFF64748B),
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    onChanged: (bool? value) {
                                      setState(() {
                                        _isTermsAccepted = value ?? false;
                                        _isSubmitted = false;
                                      });
                                      state.didChange(_isTermsAccepted);
                                      if (_isTermsAccepted && state.hasError) {
                                        state.reset();
                                      }
                                    },
                                  ),
                                  const Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          'I agree on the ',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF43474C),
                                          ),
                                        ),

                                        Text(
                                          'Terms of Service',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF3E6186),
                                          ),
                                        ),

                                        Text(
                                          ' and ',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF43474C),
                                          ),
                                        ),

                                        Text(
                                          'Privacy Policy',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF3E6186),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Виведення тексту помилки валідації під чекбоксом
                            if (state.hasError)
                              Padding(
                                padding: const EdgeInsets.only(left: 12, top: 0),
                                child: Text(
                                  state.errorText!,
                                  style: TextStyle(color: Colors.red.shade800, fontSize: 12),
                                ),
                              ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    
                    Consumer<AppAuthProvider>(
                      builder: (context, auth, child) {
                        return SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: auth.isLoading ? null : _handleRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF03192A),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: auth.isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,

                                      children: [
                                      
                                        Text(
                                          'Create account',
                                          style: TextStyle(color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.normal),
                                        ),

                                        SizedBox(width: 8,),
                                        
                                        Icon(Icons.arrow_forward,
                                        color: Colors.white,),
                                        
                                      ],
                                    )
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF43474C),
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Sign In >',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3E6186),
                      ),
                    ),
                  ),
                  
                ],
              )
            ],
          ),
          )
        ),
      ),
    );
  }
}
