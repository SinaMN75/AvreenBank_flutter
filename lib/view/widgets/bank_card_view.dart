import "package:HekmatNow/data/data.dart";
import "package:HekmatNow/main.dart";
import "package:u/utilities.dart";

class BankCardView extends StatelessWidget {
  const BankCardView(
    this.card, {
    required this.selected,
    this.height = 200,
    this.colors = AppColors.card,
    this.label,
    this.onReceived,
    super.key,
  });

  final PanInfo card;
  final bool selected;
  final double height;
  final List<Color> colors;
  final String? label;
  final VoidCallback? onReceived;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: selected ? 1 : 0.93,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
    child: AnimatedOpacity(
      opacity: selected ? 1 : 0.7,
      duration: const Duration(milliseconds: 250),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool pending = card.status == PanStatus.pendingDelivery;
          final Widget cardWidget = UCreditCardWidget(
            width: constraints.maxWidth,
            height: height,
            cardNumber: card.pan.separateCharacters(4, " "),
            expiryDate: card.expiry() ?? "**/**",
            cardHolderName: "${Core.fileInfo.value.firstName ?? "---"} ${Core.fileInfo.value.lastName ?? "---"}",
            cvvCode: card.cvv2 ?? "***",
            showBackView: false,
            obscureCardNumber: false,
            borderRadius: 24,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            chipColor: pending ? AppColors.onGradient.withValues(alpha: 0) : AppColors.cardChip,
            boxShadow: <BoxShadow>[BoxShadow(color: colors[colors.length ~/ 2].withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 10))],
            gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            logo: _logo(constraints.maxWidth),
            spreadNumberGroups: true,
            numberStyle: const TextStyle(color: AppColors.onGradient, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1),
            showCvvOnFront: true,
            cardHolderLabel: U.s.cardHolder,
            expiryLabel: U.s.expires,
            cvvLabel: "CVV2",
            labelStyle: TextStyle(color: AppColors.onGradient.withValues(alpha: 0.75), fontSize: 11),
            valueStyle: const TextStyle(color: AppColors.onGradient, fontSize: 15, fontWeight: FontWeight.bold),
            digitsFormatter: (String value) => value.toPersianNumber(),
          ).ltr();
          if (!pending || onReceived == null) return cardWidget;
          return Stack(
            children: <Widget>[
              cardWidget,
              Positioned(
                top: 14,
                left: 16,
                child: UButton(
                  title: U.s.iReceivedIt,
                  height: 34,
                  elevation: 0,
                  borderRadius: 10,
                  backgroundColor: AppColors.onGradient,
                  foregroundColor: AppColors.brand,
                  onTap: onReceived,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _logo(double cardWidth) {
    final PanStatus? status = card.status;
    final bool pending = status == PanStatus.pendingDelivery;
    final String title = status == null ? AppConstants.appName : U.s.duplicate;
    final String caption = switch (status) {
      PanStatus.pendingDelivery => U.s.deliveryFrom(card.merchant ?? ""),
      PanStatus.delivered => U.s.delivered,
      null => label ?? U.s.creditCard,
    };
    return SizedBox(
      width: (cardWidth - (pending ? 180 : 96)).clamp(72, cardWidth).toDouble(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: <Widget>[
          UTextTitleMedium(title, color: AppColors.onGradient, fontWeight: FontWeight.bold, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis),
          UTextLabelSmall(caption, color: AppColors.onGradient, textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
