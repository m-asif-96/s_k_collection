import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/widgets/store_scaffold.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/app_validators.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/storefront_module/checkout/controller/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(width);

    return StoreScaffold(
      hidePurchasePopup: true,
      child: PageContainer(
        maxWidth: 1080,
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveLayout.horizontalPadding(width),
          vertical: isDesktop ? 42 : 28,
        ),
        child: Obx(() {
          if (controller.cart.isEmpty && !controller.isSubmitting.value) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 68, horizontal: 24),
              decoration: BoxDecoration(
                color: AppColors.brand50,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.brand200),
              ),
              child: Column(
                children: [
                  Text(
                    'Nothing to check out yet',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand950,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Add your favourite outfits to your bag before checking out.',
                    style: TextStyle(color: AppColors.slate600),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () => Get.offAllNamed(AppRoutes.home),
                    child: const Text('Browse Collection'),
                  ),
                ],
              ),
            );
          }

          return Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Checkout',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: isDesktop ? 36 : 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 18),

                // Optional consent banner (matches checkout.blade.php)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brand50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.brand200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: controller.purchasePopupConsent.value,
                        onChanged: controller.toggleConsent,
                      ),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            "Optional: show my first name, city and purchased product in the store's recent-purchase popup after confirmation. My contact details and address remain private.",
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.5,
                              color: AppColors.slate600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildFormColumns()),
                      const SizedBox(width: 32),
                      SizedBox(width: 350, child: _buildSummaryCard()),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildFormColumns(),
                      const SizedBox(height: 24),
                      _buildSummaryCard(),
                    ],
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFormColumns() {
    return Column(
      children: [
        // Contact & Delivery card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Contact & Delivery',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: controller.nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  hintText: 'Ayesha Khan',
                ),
                validator: (v) => AppValidators.requiredField(v, 'Full name'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email *',
                        hintText: 'ayesha@example.com',
                      ),
                      validator: AppValidators.email,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextFormField(
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone / WhatsApp *',
                        hintText: '0300-1234567',
                      ),
                      validator: AppValidators.phonePk,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller.addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Complete Delivery Address *',
                  hintText: 'House #, Street, Area / Block',
                ),
                validator: (v) => AppValidators.minLength(v, 8, 'Address'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller.cityController,
                      decoration: const InputDecoration(
                        labelText: 'City *',
                        hintText: 'Lahore',
                      ),
                      validator: (v) => AppValidators.requiredField(v, 'City'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextFormField(
                      controller: controller.notesController,
                      decoration: const InputDecoration(
                        labelText: 'Delivery Notes (Optional)',
                        hintText: 'Call before delivery',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Payment Method card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payment Method',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 14),
                _PaymentOption(
                  value: 'cod',
                  selectedValue: controller.paymentMethod.value,
                  title: 'Cash on Delivery (COD)',
                  subtitle: 'Pay in cash when your parcel arrives at your doorstep.',
                  onTap: () => controller.selectPayment('cod'),
                ),
                const SizedBox(height: 10),
                _PaymentOption(
                  value: 'card',
                  selectedValue: controller.paymentMethod.value,
                  title: 'Pay by Card / Bank Transfer',
                  subtitle:
                      'Online payment integration coming with Firebase launch — order stays reserved.',
                  onTap: () => controller.selectPayment('card'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 16),
            ...controller.cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        item.product.image,
                        width: 48,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brand950,
                            ),
                          ),
                          Text(
                            'Qty ${item.qty} • Size ${item.selectedSize}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppFormatters.formatPkr(item.subtotal),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(fontSize: 13.5, color: AppColors.slate500),
                ),
                Text(
                  AppFormatters.formatPkr(controller.cart.subtotal),
                  style: const TextStyle(fontSize: 13.5, color: AppColors.slate800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Shipping',
                  style: TextStyle(fontSize: 13.5, color: AppColors.slate500),
                ),
                Text(
                  controller.cart.shippingFee == 0
                      ? 'FREE'
                      : AppFormatters.formatPkr(controller.cart.shippingFee),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: controller.cart.shippingFee == 0
                        ? AppColors.emerald
                        : AppColors.slate800,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                Text(
                  AppFormatters.formatPkr(controller.cart.grandTotal),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand900,
                  ),
                ),
              ],
            ),
            if (controller.errorMessage.value.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                controller.errorMessage.value,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: controller.isSubmitting.value
                  ? null
                  : controller.placeOrder,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: controller.isSubmitting.value
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.value,
    required this.selectedValue,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String value;
  final String selectedValue;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = value == selectedValue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.brand50 : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.brand600 : AppColors.slate200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.brand700 : AppColors.slate400,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
