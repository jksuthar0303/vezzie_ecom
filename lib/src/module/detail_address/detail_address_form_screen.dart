import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';
import 'package:vezzie_ecom/src/Resource/components/app_bar_with_search.dart';
import 'package:vezzie_ecom/src/Resource/components/round_button.dart';
import 'package:vezzie_ecom/src/module/controller/profile_controller.dart';

class DetailAddressScreenForm extends StatefulWidget {
  const DetailAddressScreenForm({
    super.key,
    required this.mobileNumber,
    this.forUpdate = false,
    this.addNewAddress = false,
  });

  final String mobileNumber;
  final bool forUpdate;
  final bool addNewAddress;

  @override
  State<DetailAddressScreenForm> createState() =>
      _DetailAddressScreenFormState();
}

class _DetailAddressScreenFormState extends State<DetailAddressScreenForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<ProfileController>();

      profile.resetForm();

      profile.loadProfile(
        addNewAddress: widget.addNewAddress,
        mobileNumber: widget.mobileNumber,
      );
    });
  }

  void _onSubmit(ProfileController profile) {
    if (!_formKey.currentState!.validate()) return;

    widget.addNewAddress
        ? profile.addNewAddress(context)
        : profile.updateProfile(context);
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>();

    return Scaffold(
      appBar: CustomAppBarWithSearch(
        showBackButton: true,
        title: widget.addNewAddress ? "Add New Address" : "Update Profile",
        height: 60,
        topPadding: 5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _input(profile.fullName, "Full Name", validator: _required),
              _input(
                profile.mobile,
                "Mobile Number",
                type: TextInputType.phone,
                enabled: widget.addNewAddress,
                validator: (v) {
                  if (v!.isEmpty) return "Enter mobile number";
                  if (v.length != 10) return "Invalid mobile number";
                  return null;
                },
              ),
              _input(profile.email, "Email (optional)",
                  type: TextInputType.emailAddress),
              _input(profile.address, "Address & Landmark",
                  validator: _required),
              if (widget.addNewAddress)
                _input(profile.addressLine2, "Address Line 2"),
              Row(
                children: [
                  Expanded(
                      child:
                          _input(profile.city, "City", validator: _required)),
                  const SizedBox(width: 12),
                  Expanded(
                      child:
                          _input(profile.state, "State", validator: _required)),
                ],
              ),
              _input(
                profile.pinCode,
                "Pin Code",
                type: TextInputType.number,
                validator: (v) {
                  if (v!.isEmpty) return "Pin code required";
                  if (v.length != 6) return "Invalid pin code";
                  return null;
                },
              ),
              const SizedBox(height: 20),
              RoundButton(
                title: widget.addNewAddress ? "Save Address" : "Update Profile",
                pinkButton: true,
                loading: profile.loading,
                radius: 14,
                height: 46,
                onPress: () => _onSubmit(profile),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? v) => v == null || v.isEmpty ? "Required" : null;

  Widget _input(
    TextEditingController controller,
    String hint, {
    TextInputType type = TextInputType.text,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        cursorColor: AppColors.buttonColor,
        keyboardType: type,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.buttonColor,
              width: 1.6,
            ),
          ),
        ),
      ),
    );
  }
}
