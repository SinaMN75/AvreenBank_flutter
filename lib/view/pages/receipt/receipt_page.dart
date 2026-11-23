import "package:HekmatNow/data/data.dart";
import "package:HekmatNow/main.dart";
import "package:HekmatNow/view/pages/receipt/receipt_controller.dart";
import "package:u/utilities.dart";

class ReceiptPage extends StatefulWidget {
  const ReceiptPage({required this.logId, super.key});

  final String logId;

  @override
  State<ReceiptPage> createState() => _ReceiptPageState();
}

class _ReceiptPageState extends UState<ReceiptPage> {
  final UWidgetToImageController controller = UWidgetToImageController();
  final ReceiptController c = ReceiptController();

  @override
  void initState() {
    c.init(logId: widget.logId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) => UScaffold(
    appBar: AppBar(title: Text(U.s.transactionReceipt)),
    body: UObx(() {
      if (c.state.isLoading()) return const UProgressCircular().pOnly(top: 32).alignAtTopCenter();
      if (c.state.isError()) return UErrorRetry(onTap: c.read).pOnly(top: 32).alignAtTopCenter();
      return UColumn(
        scrollable: Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        spacing: 16,
        children: <Widget>[
          UWidgetToImage(controller: controller, child: _receipt(scheme)),
          _actions(scheme),
        ],
      );
    }),
  );

  Widget _receipt(ColorScheme scheme) {
    final TransactionDetailResponse? d = c.detail;
    if (d == null) return const SizedBox.shrink();
    return UContainer(
      color: scheme.surface,
      radius: 20,
      border: Border.all(color: scheme.outlineVariant),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      child: UColumn(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: <Widget>[
          _header(scheme, d),
          Divider(color: scheme.outlineVariant),
          ..._rows(scheme, d),
        ],
      ),
    );
  }

  Widget _header(ColorScheme scheme, TransactionDetailResponse d) => UColumn(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: <Widget>[
      const UIconBackground(Icons.receipt_long_outlined, color: AppColors.brand, size: 58),
      UTextTitleMedium(d.merchantName.isNotNullOrEmpty() ? d.merchantName! : U.s.transactionReceipt),
    ],
  );

  List<Widget> _rows(ColorScheme scheme, TransactionDetailResponse d) => <Widget>[
    if (d.stan.isNotNullOrEmpty()) _row(scheme, U.s.traceNumber, d.stan!),
    if ((d.discountAmount ?? 0) > 0) _row(scheme, U.s.discount, d.discountAmount.rial()),
    if (d.loanId.isNotNullOrEmpty()) _row(scheme, U.s.loanId, d.loanId!),
    if (d.accountTypes.isNotEmpty) const Divider(),
    ...d.accountTypes.map((TransactionAccount e) => _row(scheme, e.accountTypeName ?? e.accountType ?? "", e.amount.rial())),
    if (d.logMessage.isNotNullOrEmpty()) _row(scheme, U.s.description, d.logMessage!),
  ];

  Widget _row(ColorScheme scheme, String key, String value) => UKeyValue(
    leading: UTextBodySmall(key, color: scheme.onSurfaceVariant),
    trailing: UTextBodyMedium(
      value,
      fontWeight: FontWeight.w600,
      textAlign: TextAlign.end,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      expanded: 1,
    ),
    crossAxisAlignment: CrossAxisAlignment.start,
  );

  Widget _actions(ColorScheme scheme) => UColumn(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: <Widget>[
      UButton(title: U.s.share, icon: const Icon(Icons.share_outlined), onTap: _share, foregroundColor: scheme.onPrimary, fullWidth: true),
      Row(
        spacing: 8,
        children: <Widget>[
          UButton(title: U.s.saveItem(U.s.image), icon: const Icon(Icons.image_outlined), type: UButtonType.outlined, onTap: _save, expanded: 1),
          UButton(title: U.s.copy, icon: const Icon(Icons.copy_rounded), type: UButtonType.outlined, onTap: _copy, expanded: 1),
        ],
      ),
    ],
  );

  Future<void> _share() async {
    final UShareResult? result = await UShare.widgetImage(
      controller,
      name: "receipt_${c.detail?.stan ?? widget.logId}.png",
      text: _receiptText(),
    );
    if (result == null) UToast.errorToast(message: U.s.somethingWentWrong);
  }

  Future<void> _save() async {
    final Uint8List? bytes = await controller.capture();
    if (bytes == null) {
      UToast.errorToast(message: U.s.somethingWentWrong);
      return;
    }
    final File file = await UFile.writeToFile(bytes, extension: "png");
    UToast.successToast(message: "${U.s.screenshotSaved}\n${file.path}");
  }

  void _copy() => UClipboard.set(_receiptText(), snackBar: true);

  String _receiptText() => c.detail?.receiptText() ?? U.s.transactionReceipt;
}
