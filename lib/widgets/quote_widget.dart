import 'package:flutter/material.dart';
import '../models/quote_model.dart';
import '../services/quote_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'package:skeletonizer/skeletonizer.dart';

class QuoteWidget extends StatelessWidget {
  const QuoteWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuoteModel>(
      future: QuoteService().fetchRandomQuote(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Skeletonizer(
            enabled: true,
            child: _buildQuoteCard(
              QuoteModel(
                content: "This is a placeholder for the motivational quote that is currently loading from the API server.",
                author: "Placeholder Author",
              ),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox.shrink();
        }
        
        return _buildQuoteCard(snapshot.data!);
      },
    );
  }

  Widget _buildQuoteCard(QuoteModel quote) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote, color: Colors.white70, size: 30),
          const SizedBox(height: 8),
          Text(
            quote.content,
            style: AppTypography.style16SemiBold.copyWith(
              color: Colors.white,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "- ${quote.author}",
              style: AppTypography.style14Regular.copyWith(
                color: AppColors.whiteB70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
