import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import 'dart:async';
import 'dart:ui';
import 'package:image_picker/image_picker.dart';
import '../../utils/responsive.dart';
import '../../models/models.dart';
import '../../services/restaurant_service.dart';
import '../../services/upload_service.dart';
import '../../core/token_storage.dart';
import '../../providers/user_provider.dart';
import '../onboarding/login_screen.dart';
import 'restaurant_waiting_screen.dart';

// ─────────────────────────────────────────────────────────
// Provider — Partner Form State
// ─────────────────────────────────────────────────────────
class PartnerFormProvider extends ChangeNotifier {
  int currentStep = 0;
  bool isLoading = false;
  bool isSubmitted = false;

  // Step 1 — Basic Info
  String restaurantName = '';
  String ownerName = '';
  String location = '';
  String phone = '';

  // Step 2 — Restaurant Details
  String email = '';
  String address = '';
  String cuisineType = '';
  List<String> cuisineTypes = [];
  String fssaiNumber = '';

  // Step 3 — Media
  Uint8List? imageBytes;
  String? imageName;

  final List<String> cuisineOptions = [
    'South Indian',
    'North Indian',
    'Chinese',
    'Biryani',
    'Fast Food',
    'Bakery & Sweets',
    'Beverages',
    'Multi-Cuisine',
    'Other',
  ];

  void nextStep() {
    if (currentStep < 2) {
      currentStep++;
      notifyListeners();
    }
  }

  void prevStep() {
    if (currentStep > 0) {
      currentStep--;
      notifyListeners();
    }
  }

  void goTo(int step) {
    currentStep = step;
    notifyListeners();
  }

  /// Picks an image using image_picker (works on web + mobile).
  /// Stores bytes in-memory as Uint8List for universal compatibility.
  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final XFile? xFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85, // slight compression
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (xFile == null) return;

      // Read as bytes — works on both web (no File path) and mobile
      final bytes = await xFile.readAsBytes();
      if (bytes.isEmpty) {
        debugPrint('⚠️ Image bytes are empty');
        return;
      }

      imageBytes = Uint8List.fromList(bytes);
      imageName = xFile.name;
      notifyListeners();
    } catch (e) {
      debugPrint('⛔ Image pick error: $e');
    }
  }

  Future<bool> submit(BuildContext context) async {
    // 1. Validate required fields
    if (restaurantName.trim().isEmpty || 
        ownerName.trim().isEmpty || 
        phone.trim().isEmpty || 
        location.trim().isEmpty ||
        email.trim().isEmpty ||
        address.trim().isEmpty ||
        fssaiNumber.trim().isEmpty ||
        cuisineTypes.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields before submitting.'), backgroundColor: Colors.red),
        );
      }
      return false;
    }

    if (isLoading) return false; // Prevent multiple clicks

    isLoading = true;
    notifyListeners();

    try {
      // Get User ID
      final userProv = Provider.of<UserProvider>(context, listen: false);
      String uid = userProv.phone;
      
      // Fallback if provider state was lost during reload
      if (uid.isEmpty) {
        uid = 'demo_user_1234567890'; // fallback for demo
      }

      String imageUrl = '';
      if (imageBytes != null) {
        imageUrl = await UploadService().uploadImage(
          imageBytes!, imageName ?? 'image.jpg', type: 'restaurant');
      }

      final newRestaurant = await RestaurantService().registerRestaurant({
        'shopName': restaurantName.trim(),
        'ownerName': ownerName.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'town': location.trim(),
        'address': address.trim(),
        'cuisineType': cuisineTypes.first,
        'cuisineTypes': cuisineTypes,
        'fssaiNumber': fssaiNumber.trim(),
        'status': 'pending',
        'restaurantImageUrl': imageUrl,
      });

      debugPrint('Restaurant registered successfully');

      // Wait 10 seconds before moving to the next screen
      await Future.delayed(const Duration(seconds: 10));

      isLoading = false;
      isSubmitted = true;
      notifyListeners();
      
      // Navigate to waiting screen using pushReplacement so they can't go back to the form easily
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => RestaurantWaitingScreen(restaurant: newRestaurant)),
        );
      }
      return true;
    } catch (e) {
      debugPrint('Error submitting restaurant: $e');
      isLoading = false;
      notifyListeners();
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit application: ${e.toString().replaceAll('Exception: ', '')}'), 
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return false;
    }
  }

  void reset() {
    currentStep = 0;
    isLoading = false;
    isSubmitted = false;
    restaurantName = '';
    ownerName = '';
    location = '';
    phone = '';
    email = '';
    address = '';
    cuisineType = '';
    cuisineTypes = [];
    fssaiNumber = '';
    imageBytes = null;
    imageName = null;
    notifyListeners();
  }
}

// ─────────────────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────────────────
const _zomato = Color(0xFFEF3F2F);
const _zomaLight = Color(0xFFFEECEB);
const _grey = Color(0xFF777777);
const _border = Color(0xFFE5E5E5);

// ─────────────────────────────────────────────────────────
// MAIN SCREEN
// ─────────────────────────────────────────────────────────
class RestaurantPartnerPage extends StatelessWidget {
  const RestaurantPartnerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PartnerFormProvider(),
      child: const _RestaurantPartnerView(),
    );
  }
}

class _RestaurantPartnerView extends StatelessWidget {
  const _RestaurantPartnerView();

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final provider = context.watch<PartnerFormProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: provider.isSubmitted
          ? _SuccessView(onReset: () => provider.reset())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const _HeroSection(),
                      Positioned(
                        left: R.wp(4.5),
                        right: R.wp(4.5),
                        bottom: -R.hp(3.0),
                        child: _StepperHeader(currentStep: provider.currentStep),
                      ),
                    ],
                  ),
                  SizedBox(height: R.hp(4.0)),
                  _FormBody(provider: provider),
                  SizedBox(height: R.hp(6.0)),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// HERO SECTION
// ─────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  Future<void> _backToLogin(BuildContext context) async {
    await TokenStorage.clearAll();
    if (!context.mounted) return;
    context.read<UserProvider>().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen(town: '')),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF090909), Color(0xFF171717), Color(0xFF3A0B0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34.0),
          bottomRight: Radius.circular(34.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 40.0,
            offset: Offset(0, 18.0),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Glowing blob top right
          Positioned(
            right: -R.wp(15.0),
            top: -R.hp(5.0),
            child: Container(
              width: R.wp(50.0),
              height: R.wp(50.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFEF3F2F).withOpacity(0.38),
                    const Color(0xFFEF3F2F).withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          // Glowing blob bottom left
          Positioned(
            left: -R.wp(10.0),
            bottom: R.hp(2.0),
            child: Container(
              width: R.wp(35.0),
              height: R.wp(35.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.08),
                    Colors.white.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: EdgeInsets.fromLTRB(R.wp(6.0), R.hp(5.0), R.wp(6.0), R.hp(7.0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button (glass pill)
                GestureDetector(
                  onTap: () => _backToLogin(context),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: R.wp(3.5), vertical: R.hp(1.0)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withOpacity(0.14)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios_new,
                                color: Colors.white, size: R.wp(3.5)),
                            SizedBox(width: R.wp(1.5)),
                            Text('Back',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: R.sp(3.5),
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: R.hp(3.0)),
                // Red/white glass badge
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: R.wp(3.2), vertical: R.hp(1.0)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF3F2F).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.28)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.restaurant, color: Colors.white, size: R.wp(4.0)),
                      SizedBox(width: R.wp(2.0)),
                      Text(
                        'Restaurant Partner Program',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: R.sp(3.0),
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: R.hp(2.0)),
                Text(
                  'Partner with BiteX99.in',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: R.sp(8.0),
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -0.8,
                  ),
                ),
                SizedBox(height: R.hp(1.0)),
                Text(
                  'Grow your restaurant business with online orders, local reach, and smart delivery support.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.78),
                    fontSize: R.sp(3.8),
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: R.hp(3.0)),
                // Stats row with translucent glass cards
                Row(
                  children: [
                    Expanded(child: _statBadge('10,000+', 'Restaurants')),
                    SizedBox(width: R.wp(2.5)),
                    Expanded(child: _statBadge('5 Lakh+', 'Orders/month')),
                    SizedBox(width: R.wp(2.5)),
                    Expanded(child: _statBadge('Zero', 'Setup Fee')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBadge(String value, String label) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: R.wp(2.0), vertical: R.hp(1.5)),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: R.sp(4.2),
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: R.hp(0.5)),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.68),
                  fontSize: R.sp(2.6),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// STEPPER HEADER
// ─────────────────────────────────────────────────────────
class _StepperHeader extends StatelessWidget {
  final int currentStep;
  const _StepperHeader({required this.currentStep});

  static const _steps = ['Basic Info', 'Details', 'Upload'];

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: R.hp(2.0), horizontal: R.wp(4.0)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24.0,
            offset: const Offset(0, 10.0),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            // Connector line
            int stepBefore = i ~/ 2;
            bool done = currentStep > stepBefore;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 2.5,
                color: done ? const Color(0xFFEF3F2F) : const Color(0xFFE5E5E5),
              ),
            );
          }
          final step = i ~/ 2;
          final done = currentStep > step;
          final active = currentStep == step;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: R.wp(9.0),
                height: R.wp(9.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? const Color(0xFF0F0F0F)
                      : active
                          ? const Color(0xFFEF3F2F)
                          : const Color(0xFFF8F8F8),
                  border: Border.all(
                    color: done
                        ? const Color(0xFF0F0F0F)
                        : active
                            ? const Color(0xFFEF3F2F)
                            : const Color(0xFFE5E5E5),
                    width: 2.0,
                  ),
                ),
                child: Center(
                  child: done
                      ? Icon(Icons.check, color: Colors.white, size: R.wp(4.5))
                      : Text(
                          '${step + 1}',
                          style: TextStyle(
                            color: active ? Colors.white : const Color(0xFF777777),
                            fontWeight: FontWeight.w800,
                            fontSize: R.sp(3.5),
                          ),
                        ),
                ),
              ),
              SizedBox(height: R.hp(0.8)),
              Text(
                _steps[step],
                style: TextStyle(
                  fontSize: R.sp(3.0),
                  color: done
                      ? const Color(0xFF0F0F0F)
                      : active
                          ? const Color(0xFFEF3F2F)
                          : const Color(0xFF777777),
                  fontWeight: active || done ? FontWeight.w800 : FontWeight.normal,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// FORM BODY — dispatches to correct step
// ─────────────────────────────────────────────────────────
class _FormBody extends StatelessWidget {
  final PartnerFormProvider provider;
  const _FormBody({required this.provider});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position:
              Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero)
                  .animate(anim),
          child: child,
        ),
      ),
      child: switch (provider.currentStep) {
        0 => _Step1(provider: provider, key: const ValueKey(0)),
        1 => _Step2(provider: provider, key: const ValueKey(1)),
        _ => _Step3(provider: provider, key: const ValueKey(2)),
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// STEP 1 — Basic Info
// ─────────────────────────────────────────────────────────
class _Step1 extends StatefulWidget {
  final PartnerFormProvider provider;
  const _Step1({required this.provider, super.key});

  @override
  State<_Step1> createState() => _Step1State();
}

class _Step1State extends State<_Step1> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl =
      TextEditingController(text: widget.provider.restaurantName);
  late final _ownerCtrl =
      TextEditingController(text: widget.provider.ownerName);
  late final _locCtrl = TextEditingController(text: widget.provider.location);
  late final _phoneCtrl = TextEditingController(text: widget.provider.phone);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ownerCtrl.dispose();
    _locCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_formKey.currentState!.validate()) {
      widget.provider.restaurantName = _nameCtrl.text.trim();
      widget.provider.ownerName = _ownerCtrl.text.trim();
      widget.provider.location = _locCtrl.text.trim();
      widget.provider.phone = _phoneCtrl.text.trim();
      widget.provider.nextStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return _StepCard(
      stepTitle: 'Basic Information',
      stepSubtitle: 'Tell us about your restaurant and you',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _PartnerField(
              controller: _nameCtrl,
              label: 'Restaurant Name',
              hint: 'e.g. Hotel Annapurna',
              icon: Icons.storefront_outlined,
              validator: (v) =>
                  v!.trim().isEmpty ? 'Restaurant name is required' : null,
            ),
            SizedBox(height: R.hp(2.0)),
            _PartnerField(
              controller: _ownerCtrl,
              label: 'Owner Name',
              hint: 'Your full name',
              icon: Icons.person_outline,
              validator: (v) =>
                  v!.trim().isEmpty ? 'Owner name is required' : null,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: R.hp(2.0)),
            _PartnerField(
              controller: _locCtrl,
              label: 'Location / City',
              hint: 'e.g. KR Nagar, Mysuru',
              icon: Icons.location_city_outlined,
              validator: (v) =>
                  v!.trim().isEmpty ? 'Location is required' : null,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: R.hp(2.0)),
            _PartnerField(
              controller: _phoneCtrl,
              label: 'Phone Number',
              hint: '10-digit mobile number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              prefixText: '+91  ',
              validator: (v) {
                if (v!.trim().isEmpty) return 'Phone number is required';
                if (v.trim().length != 10) return 'Enter valid 10-digit number';
                return null;
              },
            ),
            SizedBox(height: R.hp(3.5)),
            _PrimaryButton(
                label: 'Next: Restaurant Details',
                onTap: _next,
                icon: Icons.arrow_forward),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// STEP 2 — Restaurant Details
// ─────────────────────────────────────────────────────────
class _Step2 extends StatefulWidget {
  final PartnerFormProvider provider;
  const _Step2({required this.provider, super.key});

  @override
  State<_Step2> createState() => _Step2State();
}

class _Step2State extends State<_Step2> {
  final _formKey = GlobalKey<FormState>();
  late final _emailCtrl = TextEditingController(text: widget.provider.email);
  late final _addressCtrl =
      TextEditingController(text: widget.provider.address);
  late final _fssaiCtrl =
      TextEditingController(text: widget.provider.fssaiNumber);
  late final Set<String> _selectedCuisines;

  @override
  void initState() {
    super.initState();
    _selectedCuisines = {
      ...widget.provider.cuisineTypes,
      if (widget.provider.cuisineTypes.isEmpty &&
          widget.provider.cuisineType.isNotEmpty)
        ...widget.provider.cuisineType
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty),
    };
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _fssaiCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCuisines.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one cuisine')),
        );
        return;
      }
      widget.provider.email = _emailCtrl.text.trim();
      widget.provider.address = _addressCtrl.text.trim();
      widget.provider.cuisineTypes = _selectedCuisines.toList();
      widget.provider.cuisineType = widget.provider.cuisineTypes.join(', ');
      widget.provider.fssaiNumber = _fssaiCtrl.text.trim();
      widget.provider.nextStep();
    }
  }

  void _toggleCuisine(String cuisine) {
    setState(() {
      if (_selectedCuisines.contains(cuisine)) {
        _selectedCuisines.remove(cuisine);
      } else {
        _selectedCuisines.add(cuisine);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return _StepCard(
      stepTitle: 'Restaurant Details',
      stepSubtitle: 'Help customers find and trust your restaurant',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _PartnerField(
              controller: _emailCtrl,
              label: 'Email Address',
              hint: 'business@example.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v!.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim()))
                  return 'Enter a valid email';
                return null;
              },
            ),
            SizedBox(height: R.hp(2.0)),
            _PartnerField(
              controller: _addressCtrl,
              label: 'Restaurant Address',
              hint: 'Building, Street, Area, City',
              icon: Icons.location_on_outlined,
              maxLines: 3,
              validator: (v) =>
                  v!.trim().isEmpty ? 'Address is required' : null,
              textCapitalization: TextCapitalization.sentences,
            ),
            SizedBox(height: R.hp(2.0)),
            // Cuisine Dropdown
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FieldLabel('Cuisine Types'),
                SizedBox(height: R.hp(0.8)),
                PopupMenuButton<String>(
                  onSelected: _toggleCuisine,
                  itemBuilder: (context) => widget.provider.cuisineOptions
                      .map(
                        (c) => CheckedPopupMenuItem<String>(
                          value: c,
                          checked: _selectedCuisines.contains(c),
                          child: Text(c),
                        ),
                      )
                      .toList(),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(minHeight: R.hp(6.0)),
                    padding: EdgeInsets.symmetric(
                      horizontal: R.wp(4.0),
                      vertical: R.hp(1.6),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(17.0),
                      border: Border.all(color: const Color(0xFFE7E7E7)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.restaurant_menu_outlined,
                            color: const Color(0xFFEF3F2F), size: R.wp(5.0)),
                        SizedBox(width: R.wp(2.5)),
                        Expanded(
                          child: Text(
                            _selectedCuisines.isEmpty
                                ? 'Select cuisine types'
                                : _selectedCuisines.join(', '),
                            style: TextStyle(
                              color: _selectedCuisines.isEmpty
                                  ? Colors.grey.shade400
                                  : const Color(0xFF151515),
                              fontSize: R.sp(3.8),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: Color(0xFF777777)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: R.hp(2.0)),
            _PartnerField(
              controller: _fssaiCtrl,
              label: 'FSSAI License Number',
              hint: '14-digit license number',
              icon: Icons.verified_outlined,
              keyboardType: TextInputType.number,
              maxLength: 14,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v!.trim().isEmpty) return 'FSSAI number is required';
                if (v.trim().length < 14) return 'FSSAI must be 14 digits';
                return null;
              },
            ),
            SizedBox(height: R.hp(3.5)),
            Row(
              children: [
                Expanded(
                  child: _SecondaryButton(
                    label: 'Back',
                    icon: Icons.arrow_back,
                    onTap: () => widget.provider.prevStep(),
                  ),
                ),
                SizedBox(width: R.wp(3.0)),
                Expanded(
                  flex: 2,
                  child: _PrimaryButton(
                      label: 'Next: Upload Photo',
                      onTap: _next,
                      icon: Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// DASHED BORDER PAINTER
// ─────────────────────────────────────────────────────────
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final double radius;

  _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.gap = 4.0,
    this.dash = 6.0,
    this.radius = 16.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      ));

    final dashPath = Path();
    double distance = 0.0;
    for (final metric in path.computeMetrics()) {
      while (distance < metric.length) {
        dashPath.addPath(
          metric.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      gap != oldDelegate.gap ||
      dash != oldDelegate.dash ||
      radius != oldDelegate.radius;
}

// ─────────────────────────────────────────────────────────
// STEP 3 — Upload
// ─────────────────────────────────────────────────────────
class _Step3 extends StatelessWidget {
  final PartnerFormProvider provider;
  const _Step3({required this.provider, super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return _StepCard(
      stepTitle: 'Restaurant Photo',
      stepSubtitle: 'A great photo gets you more orders',
      child: Column(
        children: [
          // Upload area
          GestureDetector(
            onTap: () => provider.pickImage(),
            child: provider.imageBytes != null
                ? Container(
                    width: double.infinity,
                    height: R.hp(25.0),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(22.0),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22.0),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(provider.imageBytes!, fit: BoxFit.cover),
                          Positioned(
                            bottom: R.hp(1.5),
                            right: R.wp(3.0),
                            child: GestureDetector(
                              onTap: () => provider.pickImage(),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: R.wp(3.0), vertical: R.hp(0.8)),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.65),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit,
                                        color: Colors.white, size: R.wp(4.0)),
                                    SizedBox(width: R.wp(1.5)),
                                    Text('Change',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: R.sp(3.2))),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : CustomPaint(
                    painter: _DashedBorderPainter(
                      color: const Color(0xFFEF3F2F).withOpacity(0.38),
                      radius: 22.0,
                      strokeWidth: 1.5,
                    ),
                    child: Container(
                      width: double.infinity,
                      height: R.hp(25.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF3F2F).withOpacity(0.04),
                        borderRadius: BorderRadius.circular(22.0),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: R.wp(15.0),
                            height: R.wp(15.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF3F2F).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            child: const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: Color(0xFFEF3F2F),
                              size: 30.0,
                            ),
                          ),
                          SizedBox(height: R.hp(2.0)),
                          Text(
                            'Tap to upload restaurant photo',
                            style: TextStyle(
                              fontSize: R.sp(3.8),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF151515),
                            ),
                          ),
                          SizedBox(height: R.hp(0.8)),
                          const Text(
                            'JPG, PNG supported • Max 10MB',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF777777),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          if (provider.imageName != null) ...[
            SizedBox(height: R.hp(1.5)),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: R.wp(4.0), vertical: R.hp(1.0)),
              decoration: BoxDecoration(
                color: const Color(0xFFEF3F2F).withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.18)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: Color(0xFFEF3F2F), size: 20),
                  SizedBox(width: R.wp(2.0)),
                  Expanded(
                    child: Text(
                      provider.imageName!,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF151515), fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: R.hp(2.5)),
          // Tips card
          Container(
            padding: EdgeInsets.all(R.wp(4.5)),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: Color(0xFFEF3F2F), size: 20),
                    SizedBox(width: R.wp(2.0)),
                    Text('Photo Tips',
                        style: TextStyle(
                            fontSize: R.sp(3.8),
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF151515))),
                  ],
                ),
                SizedBox(height: R.hp(1.0)),
                ...[
                  'Use a well-lit, clear photo of your restaurant',
                  'Show your dining area or signature dish',
                  'Avoid blurry or dark photos',
                ].map((tip) => Padding(
                      padding: EdgeInsets.only(top: R.hp(0.5)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFEF3F2F),
                                  fontWeight: FontWeight.bold)),
                          Expanded(
                              child: Text(tip,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF777777)))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
          SizedBox(height: R.hp(3.5)),
          // Review Summary
          _ReviewCard(provider: provider),
          SizedBox(height: R.hp(3.0)),
          // Buttons
          Row(
            children: [
              Expanded(
                child: _SecondaryButton(
                  label: 'Back',
                  icon: Icons.arrow_back,
                  onTap: () => provider.prevStep(),
                ),
              ),
              SizedBox(width: R.wp(3.0)),
              Expanded(
                flex: 2,
                child: _SubmitButton(provider: provider),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// REVIEW SUMMARY CARD
// ─────────────────────────────────────────────────────────
class _ReviewCard extends StatelessWidget {
  final PartnerFormProvider provider;
  const _ReviewCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(R.wp(5.0)),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.summarize_outlined, color: const Color(0xFFEF3F2F), size: R.wp(5.5)),
              SizedBox(width: R.wp(2.0)),
              Text(
                'Application Summary',
                style: TextStyle(
                  fontSize: R.sp(4.2),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF151515),
                ),
              ),
            ],
          ),
          Divider(height: R.hp(2.5), color: const Color(0xFFE5E5E5)),
          _reviewRow('Restaurant', provider.restaurantName),
          _reviewRow('Owner', provider.ownerName),
          _reviewRow('Location', provider.location),
          _reviewRow('Phone', '+91 ${provider.phone}'),
          _reviewRow('Email', provider.email),
          _reviewRow('Cuisine', provider.cuisineType),
          _reviewRow('FSSAI No.', provider.fssaiNumber),
          _reviewRow('Photo', provider.imageName ?? 'Not uploaded (optional)'),
        ],
      ),
    );
  }

  Widget _reviewRow(String key, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: R.hp(0.6)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: R.wp(28.0),
            child: Text(
              key,
              style: TextStyle(
                fontSize: R.sp(3.5),
                color: const Color(0xFF777777),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: TextStyle(
                fontSize: R.sp(3.5),
                fontWeight: FontWeight.w700,
                color: value.isEmpty ? const Color(0xFF777777).withOpacity(0.5) : const Color(0xFF1F1F1F),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// SUBMIT BUTTON
// ─────────────────────────────────────────────────────────
class _SubmitButton extends StatelessWidget {
  final PartnerFormProvider provider;
  const _SubmitButton({required this.provider});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Container(
      width: double.infinity,
      height: 54.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.0),
        gradient: const LinearGradient(
          colors: [Color(0xFFEF3F2F), Color(0xFFC91F1F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF3F2F).withOpacity(0.28),
            blurRadius: 28.0,
            offset: const Offset(0, 12.0),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: provider.isLoading
            ? null
            : () async {
                await provider.submit(context);
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.0),
          ),
          padding: EdgeInsets.zero,
        ),
        child: provider.isLoading
            ? SizedBox(
                width: R.wp(5.5),
                height: R.wp(5.5),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.send_rounded, size: R.wp(5.0), color: Colors.white),
                    SizedBox(width: R.wp(2.0)),
                    Text(
                      'Submit Application',
                      style: TextStyle(
                        fontSize: R.sp(4.0),
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// SUCCESS VIEW
// ─────────────────────────────────────────────────────────
class _SuccessView extends StatelessWidget {
  final VoidCallback onReset;
  const _SuccessView({required this.onReset});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return SingleChildScrollView(
      child: Column(
        children: [
          // Dark gradient top header
          Container(
            width: double.infinity,
            height: R.hp(38.0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF090909), Color(0xFF171717), Color(0xFF3A0B0B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(34.0),
                bottomRight: Radius.circular(34.0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 30.0,
                  offset: Offset(0, 15.0),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: R.wp(20.0),
                  height: R.wp(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEF3F2F).withOpacity(0.2),
                        blurRadius: 24.0,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: Color(0xFFEF3F2F),
                      size: 44.0,
                    ),
                  ),
                ),
                SizedBox(height: R.hp(2.5)),
                Text(
                  'Application Submitted',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: R.sp(6.5),
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: R.hp(1.0)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: R.wp(8.0)),
                  child: Text(
                    'Our team will verify your restaurant details and contact you soon.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.78),
                      fontSize: R.sp(3.8),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: R.wp(6.0), vertical: R.hp(4.0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next Steps',
                  style: TextStyle(
                    fontSize: R.sp(4.5),
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF151515),
                  ),
                ),
                SizedBox(height: R.hp(2.5)),
                // Next steps
                ...[
                  (
                    'Our team will review your application details',
                    Icons.search,
                    const Color(0xFFEF3F2F)
                  ),
                  (
                    'You\'ll receive a verification call from us',
                    Icons.call,
                    const Color(0xFF0F0F0F)
                  ),
                  (
                    'Onboarding setup and digital menu configuration',
                    Icons.restaurant_menu,
                    const Color(0xFFEF3F2F)
                  ),
                  (
                    'Go live & start receiving customer orders!',
                    Icons.delivery_dining,
                    const Color(0xFF0F0F0F)
                  ),
                ].indexed.map(((int, (String, IconData, Color)) entry) {
                  final (i, (title, icon, color)) = entry;
                  return Padding(
                    padding: EdgeInsets.only(bottom: R.hp(2.0)),
                    child: Row(
                      children: [
                        Container(
                          width: R.wp(12.0),
                          height: R.wp(12.0),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(icon, color: color, size: R.wp(5.5)),
                          ),
                        ),
                        SizedBox(width: R.wp(4.0)),
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: R.sp(3.8),
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F1F1F),
                            ),
                          ),
                        ),
                        Container(
                          width: R.wp(7.0),
                          height: R.wp(7.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F8F8),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE5E5E5)),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: R.sp(3.2),
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF777777),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                SizedBox(height: R.hp(3.0)),
                _PrimaryButton(
                  label: 'Submit Another Application',
                  icon: Icons.add_business,
                  onTap: onReset,
                ),
                SizedBox(height: R.hp(2.0)),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: R.sp(4.0),
                        color: const Color(0xFFEF3F2F),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// REUSABLE COMPONENTS
// ─────────────────────────────────────────────────────────
class _StepCard extends StatelessWidget {
  final String stepTitle;
  final String stepSubtitle;
  final Widget child;
  const _StepCard(
      {required this.stepTitle,
      required this.stepSubtitle,
      required this.child});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Container(
      margin: EdgeInsets.only(
        left: R.wp(4.5),
        right: R.wp(4.5),
        bottom: R.hp(12.0),
      ),
      padding: EdgeInsets.all(R.wp(5.5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(color: const Color(0x0A000000)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 38.0,
            offset: const Offset(0, 16.0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stepTitle,
            style: TextStyle(
              fontSize: R.sp(5.5),
              fontWeight: FontWeight.w900,
              color: const Color(0xFF151515),
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: R.hp(0.8)),
          Text(
            stepSubtitle,
            style: TextStyle(
              fontSize: R.sp(3.5),
              color: const Color(0xFF777777),
            ),
          ),
          SizedBox(height: R.hp(2.5)),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Text(
      label,
      style: TextStyle(
        fontSize: R.sp(3.2),
        fontWeight: FontWeight.w800,
        color: const Color(0xFF333333),
      ),
    );
  }
}

class _PartnerField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final TextCapitalization textCapitalization;

  const _PartnerField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.validator,
    this.inputFormatters,
    this.prefixText,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<_PartnerField> createState() => _PartnerFieldState();
}

class _PartnerFieldState extends State<_PartnerField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(widget.label),
        SizedBox(height: R.hp(0.8)),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17.0),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: const Color(0xFFEF3F2F).withOpacity(0.10),
                      blurRadius: 4,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            maxLength: widget.maxLength,
            maxLines: widget.maxLines,
            validator: widget.validator,
            inputFormatters: widget.inputFormatters,
            textCapitalization: widget.textCapitalization,
            style: TextStyle(
              fontSize: R.sp(3.8),
              color: const Color(0xFF151515),
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _isFocused ? Colors.white : const Color(0xFFFAFAFA),
              hintText: widget.hint,
              hintStyle: TextStyle(
                fontSize: R.sp(3.8),
                color: const Color(0xFF777777).withOpacity(0.5),
              ),
              counterText: '',
              prefixIcon: Icon(
                widget.icon,
                color: const Color(0xFFEF3F2F),
                size: R.wp(5.0),
              ),
              prefixText: widget.prefixText,
              prefixStyle: TextStyle(
                fontSize: R.sp(3.8),
                color: const Color(0xFF151515),
                fontWeight: FontWeight.w600,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: R.wp(4.0),
                vertical: widget.maxLines > 1 ? R.hp(2.0) : R.hp(1.8),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17.0),
                borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17.0),
                borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17.0),
                borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17.0),
                borderSide: const BorderSide(color: Colors.red, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17.0),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _PrimaryButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Container(
      width: double.infinity,
      height: 54.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.0),
        gradient: const LinearGradient(
          colors: [Color(0xFFEF3F2F), Color(0xFFC91F1F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF3F2F).withOpacity(0.28),
            blurRadius: 28.0,
            offset: const Offset(0, 12.0),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.0),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: R.sp(4.0),
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            SizedBox(width: R.wp(2.0)),
            Icon(icon, size: R.wp(5.0), color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SecondaryButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return SizedBox(
      height: 50.0,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE5E5E5), width: 1.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          foregroundColor: const Color(0xFF151515),
          padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: R.wp(4.5), color: const Color(0xFF151515)),
              SizedBox(width: R.wp(1.5)),
              Text(
                label,
                style: TextStyle(
                  fontSize: R.sp(3.8),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF151515),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
