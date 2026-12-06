import 'package:flutter/material.dart';

import 'log_stock_sheet.dart';
import 'record_sale_sheet.dart';
import 'settle_partnership_sheet.dart';

enum QuickAction { logStock, recordSale, settlePartnership }

Future<void> showActionSheet(BuildContext context, QuickAction action) {
  return switch (action) {
    QuickAction.logStock => showLogStockSheet(context),
    QuickAction.recordSale => showRecordSaleSheet(context),
    QuickAction.settlePartnership => showSettlePartnershipSheet(context),
  };
}
