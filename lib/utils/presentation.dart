import 'package:flutter/material.dart';
import 'pantry_rules.dart';

const sage = Color(0xFF56846B);
const darkGreen = Color(0xFF26372F);
const mint = Color(0xFFE6F2E9);
const cream = Color(0xFFFFF8EB);
const background = Color(0xFFF8FAF7);
const muted = Color(0xFF6B7770);

String statusLabel(ExpiryStatus status) {
  switch (status) {
    case ExpiryStatus.expired:
      return 'Expired';
    case ExpiryStatus.soon:
      return 'Soon';
    case ExpiryStatus.ok:
      return 'OK';
  }
}

Color statusColor(ExpiryStatus status) {
  switch (status) {
    case ExpiryStatus.expired:
      return const Color(0xFFAD3838);
    case ExpiryStatus.soon:
      return const Color(0xFF985D08);
    case ExpiryStatus.ok:
      return const Color(0xFF37734D);
  }
}

Color statusBackground(ExpiryStatus status) {
  switch (status) {
    case ExpiryStatus.expired:
      return const Color(0xFFFFE7E7);
    case ExpiryStatus.soon:
      return const Color(0xFFFFEAC9);
    case ExpiryStatus.ok:
      return mint;
  }
}

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String fieldLabel(ExtraField field) {
  switch (field) {
    case ExtraField.price:
      return 'Price';
    case ExtraField.storageLocation:
      return 'Storage location';
    case ExtraField.quantityAndUnit:
      return 'Quantity and unit';
  }
}
