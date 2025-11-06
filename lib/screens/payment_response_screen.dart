import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';

class PaymentResponseScreen extends StatelessWidget {
  final Map<String, dynamic>? transactionData;
  final bool isSuccess;

  const PaymentResponseScreen({
    super.key,
    this.transactionData,
    required this.isSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isSuccess ? 'Payment Successful' : 'Payment Failed'),
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color:
                      isSuccess ? AppColors.statusActive.withOpacity(0.1) : AppColors.statusCancelled.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess ? Icons.check_circle : Icons.cancel,
                  color: isSuccess ? AppColors.statusActive : AppColors.statusCancelled,
                  size: 80,
                ),
              ),
              const SizedBox(height: 32),

              // Title
              Text(
                isSuccess ? 'Payment Successful!' : 'Payment Failed',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: isSuccess ? AppColors.statusActive : AppColors.statusCancelled,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                _getDescriptionMessage(isSuccess, transactionData),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),

              // Transaction Details
              if (transactionData != null) ...[
                const SizedBox(height: 32),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transaction Details',
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildDetailRow(
                          context,
                          'Transaction ID',
                          transactionData?['fort_id']?.toString() ?? 'N/A',
                        ),
                        _buildDetailRow(
                          context,
                          'Merchant Reference',
                          transactionData?['merchant_reference']?.toString() ??
                              'N/A',
                        ),
                        _buildDetailRow(
                          context,
                          'Response Code',
                          transactionData?['response_code']?.toString() ??
                              'N/A',
                        ),
                        _buildDetailRow(
                          context,
                          'Status',
                          transactionData?['status']?.toString() ?? 'N/A',
                        ),
                        if (transactionData?['response_message'] != null)
                          _buildDetailRow(
                            context,
                            'Message',
                            transactionData!['response_message'].toString(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (isSuccess) {
                      // Navigate to dashboard
                      context.go('/dashboard');
                    } else {
                      // Go back to test payment screen to retry
                      context.go('/payment-test');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    isSuccess 
                        ? 'Continue' 
                        : (transactionData?['is_cancelled'] == true 
                            ? 'Back' 
                            : 'Try Again'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (isSuccess)
                TextButton(
                  onPressed: () {
                    // Navigate to dashboard
                    context.go('/dashboard');
                  },
                  child: const Text('Go to Dashboard'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _getDescriptionMessage(bool isSuccess, Map<String, dynamic>? transactionData) {
    if (isSuccess) {
      return 'Your payment has been processed successfully.';
    }
    
    final isCancelled = transactionData?['is_cancelled'] == true;
    final isPending = transactionData?['is_pending'] == true;
    
    if (isCancelled) {
      return 'Payment was cancelled. No charges were made.';
    }
    
    if (isPending) {
      return 'Your payment is being processed. Please wait for confirmation.';
    }
    
    return 'We encountered an issue processing your payment. Please try again.';
  }
}
