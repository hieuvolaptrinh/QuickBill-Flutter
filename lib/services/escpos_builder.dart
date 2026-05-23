import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import '../models/bill_item.dart';
import 'package:intl/intl.dart';

/// Builder tạo lệnh ESC/POS cho máy in nhiệt 80mm
class EscPosBuilder {
  final List<int> _bytes = [];

  // ── ESC/POS Constants ──────────────────────────────────────────
  static const int _esc = 0x1B;
  static const int _gs = 0x1D;

  // Số ký tự trên 1 dòng (80mm ~ 48 ký tự font normal)
  static const int lineWidth = 48;

  // Chiều rộng ảnh in (dots), 80mm ≈ 576 dots ở 203dpi
  static const int printWidthDots = 576;

  /// Lệnh khởi tạo máy in
  EscPosBuilder init() {
    _bytes.addAll([_esc, 0x40]); // ESC @
    return this;
  }

  /// Canh trái
  EscPosBuilder alignLeft() {
    _bytes.addAll([_esc, 0x61, 0x00]); // ESC a 0
    return this;
  }

  /// Canh giữa
  EscPosBuilder alignCenter() {
    _bytes.addAll([_esc, 0x61, 0x01]); // ESC a 1
    return this;
  }

  /// Canh phải
  EscPosBuilder alignRight() {
    _bytes.addAll([_esc, 0x61, 0x02]); // ESC a 2
    return this;
  }

  /// Bật/tắt in đậm
  EscPosBuilder bold(bool on) {
    _bytes.addAll([_esc, 0x45, on ? 0x01 : 0x00]); // ESC E n
    return this;
  }

  /// Kích thước chữ: 0=normal, 1=double width, 2=double height, 3=double both
  EscPosBuilder textSize(int mode) {
    int n;
    switch (mode) {
      case 1:
        n = 0x10; // double width
        break;
      case 2:
        n = 0x01; // double height
        break;
      case 3:
        n = 0x11; // double width + height
        break;
      default:
        n = 0x00; // normal
    }
    _bytes.addAll([_gs, 0x21, n]); // GS ! n
    return this;
  }

  /// In text (encode UTF-8)
  EscPosBuilder text(String content) {
    _bytes.addAll(_encodeVietnamese(content));
    return this;
  }

  /// In text + xuống dòng
  EscPosBuilder textLn(String content) {
    _bytes.addAll(_encodeVietnamese(content));
    _bytes.add(0x0A); // LF
    return this;
  }

  /// Xuống dòng
  EscPosBuilder lineFeed([int lines = 1]) {
    for (int i = 0; i < lines; i++) {
      _bytes.add(0x0A);
    }
    return this;
  }

  /// In dòng gạch ngang phân cách
  EscPosBuilder separator([String char = '-']) {
    textLn(char * lineWidth);
    return this;
  }

  /// In 2 cột: text trái và text phải
  EscPosBuilder twoColumns(String left, String right) {
    final totalLen = lineWidth;
    final rightLen = right.length;
    final leftLen = totalLen - rightLen;
    String line;
    if (left.length >= leftLen) {
      line = left.substring(0, leftLen) + right;
    } else {
      line = left + ' ' * (leftLen - left.length) + right;
    }
    textLn(line);
    return this;
  }

  /// In 4 cột cho dòng item: STT, Tên, SL, Thành tiền
  EscPosBuilder itemLine(String name, int qty, double total) {
    final formatter = NumberFormat('#,###', 'vi_VN');
    final qtyStr = qty.toString();
    final totalStr = formatter.format(total);

    // Phân bổ: tên ~28 ký tự, SL 5 ký tự, thành tiền 15 ký tự
    const nameW = 28;
    const qtyW = 5;
    const totalW = 15;

    String namePart = name.length > nameW
        ? name.substring(0, nameW)
        : name + ' ' * (nameW - name.length);
    String qtyPart = qtyStr.length >= qtyW
        ? qtyStr.substring(0, qtyW)
        : ' ' * (qtyW - qtyStr.length) + qtyStr;
    String totalPart = totalStr.length >= totalW
        ? totalStr.substring(0, totalW)
        : ' ' * (totalW - totalStr.length) + totalStr;

    textLn(namePart + qtyPart + totalPart);
    return this;
  }

  /// Cắt giấy (partial cut)
  /// ⚠️ Một số máy in không hỗ trợ - có thể comment out
  EscPosBuilder cut() {
    _bytes.addAll([_gs, 0x56, 0x01]); // GS V 1 (partial cut)
    return this;
  }

  /// In ảnh bitmap từ asset (QR code)
  /// Ảnh được convert sang đen trắng 1-bit raster
  Future<EscPosBuilder> printImage(String assetPath,
      {int maxWidth = 300}) async {
    try {
      // Load ảnh từ assets
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List imageBytes = data.buffer.asUint8List();

      // Decode ảnh
      final ui.Codec codec =
          await ui.instantiateImageCodec(imageBytes, targetWidth: maxWidth);
      final ui.FrameInfo frame = await codec.getNextFrame();
      final ui.Image image = frame.image;

      final int width = image.width;
      final int height = image.height;

      // Lấy pixel data
      final ByteData? pixelData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (pixelData == null) return this;

      final Uint8List pixels = pixelData.buffer.asUint8List();

      // Chuyển sang 1-bit đen trắng, mỗi byte = 8 pixels
      // Sử dụng ESC/POS raster bit image: GS v 0
      final int bytesPerRow = (width + 7) ~/ 8;
      final List<int> rasterData = [];

      for (int y = 0; y < height; y++) {
        for (int x = 0; x < bytesPerRow * 8; x += 8) {
          int byte = 0;
          for (int bit = 0; bit < 8; bit++) {
            final px = x + bit;
            if (px < width) {
              final idx = (y * width + px) * 4;
              final r = pixels[idx];
              final g = pixels[idx + 1];
              final b = pixels[idx + 2];
              // Grayscale threshold
              final gray = (r * 0.299 + g * 0.587 + b * 0.114).round();
              if (gray < 128) {
                byte |= (0x80 >> bit); // Pixel đen
              }
            }
          }
          rasterData.add(byte);
        }
      }

      // GS v 0 m xL xH yL yH d1...dk
      // m=0 (normal), xL xH = bytes per row, yL yH = height
      _bytes.addAll([
        _gs,
        0x76,
        0x30,
        0x00, // GS v 0, mode normal
        bytesPerRow & 0xFF,
        (bytesPerRow >> 8) & 0xFF,
        height & 0xFF,
        (height >> 8) & 0xFF,
      ]);
      _bytes.addAll(rasterData);
    } catch (e) {
      // Nếu không in được ảnh, in placeholder text
      alignCenter();
      textLn('[QR Code]');
      alignLeft();
    }
    return this;
  }

  /// Build toàn bộ bill thành bytes
  static Future<List<int>> buildBill(List<BillItem> items) async {
    final builder = EscPosBuilder();
    final formatter = NumberFormat('#,###', 'vi_VN');
    final now = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    // ── Tính tổng ──
    int totalQty = 0;
    double totalAmount = 0;
    for (var item in items) {
      if (item.isValid) {
        totalQty += item.quantity;
        totalAmount += item.totalPrice;
      }
    }

    // ── INIT ──
    builder.init();

    // ── HEADER: Tên đại lý ──
    builder.alignCenter();
    builder.bold(true);
    builder.textSize(3); // Double size
    builder.textLn('DAI LY MIEN TAY');
    builder.textSize(0);
    builder.bold(true);
    builder.textLn('Tinh Glar');
    builder.bold(false);
    builder.lineFeed();

    // ── Thông tin liên hệ ──
    builder.textSize(0);
    builder.textLn('SĐT: 0362118307');
    builder.textLn('NH: VietinBank');
    builder.textLn('CTK: Thai Van Tinh');
    builder.alignCenter();
    builder.textLn('Thon Tuoh Ktu - Xa Glar');
    builder.textLn('Tinh Gia Lai');
    builder.lineFeed();

    // ── QR Code ──
    builder.alignCenter();
    await builder.printImage('assets/images/QR.png', maxWidth: 250);
    builder.lineFeed();

    // ── Separator ──
    builder.alignLeft();
    builder.separator('=');

    // ── Ngày giờ ──
    builder.alignCenter();
    builder.textLn('HOA DON BAN HANG');
    builder.textLn(now);
    builder.alignLeft();
    builder.separator('=');

    // ── Header bảng ──
    builder.bold(true);
    const headerName = 'Ten hang';
    const headerQty = '  SL';
    const headerTotal = '    Thanh tien';
    builder.textLn(
        headerName +
        ' ' * (28 - headerName.length) +
        headerQty +
        ' ' * (5 - headerQty.length) +
        headerTotal +
        ' ' * (15 - headerTotal.length));
    builder.bold(false);
    builder.separator('-');

    // ── Danh sách hàng hóa ──
    for (var item in items) {
      if (item.isValid) {
        builder.itemLine(item.name, item.quantity, item.totalPrice);
      }
    }

    // ── Tổng cộng ──
    builder.separator('-');
    builder.bold(true);
    builder.twoColumns('Tong so luong:', totalQty.toString());
    builder.separator('=');
    builder.textSize(1); // Double width cho tổng tiền nổi bật
    builder.alignCenter();
    builder.textLn('TONG: ${formatter.format(totalAmount)} VND');
    builder.textSize(0);
    builder.bold(false);
    builder.alignLeft();
    builder.separator('=');

    // ── Lời cảm ơn ──
    builder.lineFeed();
    builder.alignCenter();
    builder.textLn('Cam on quy khach!');
    builder.textLn('Hen gap lai!');
    builder.lineFeed(3);

    // ── Cắt giấy ──
    builder.cut();

    return builder.build();
  }

  /// Trả về dữ liệu bytes đã build
  List<int> build() => List<int>.from(_bytes);

  /// Encode tiếng Việt - máy in nhiệt thường dùng CP437/CP850
  /// Fallback: gửi UTF-8, nhiều máy in hiện đại hỗ trợ
  /// ⚠️ Nếu máy in không hiển thị đúng tiếng Việt, cần chuyển sang ASCII không dấu
  List<int> _encodeVietnamese(String text) {
    // Hầu hết máy in nhiệt hiện đại hỗ trợ UTF-8
    // Nếu không, uncomment hàm _removeAccents bên dưới
    return _toAsciiNoAccent(text).codeUnits;
  }

  /// Chuyển tiếng Việt có dấu sang không dấu (fallback cho máy in cũ)
  String _toAsciiNoAccent(String text) {
    const accents =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const noAccents =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';

    String result = text;
    for (int i = 0; i < accents.length; i++) {
      result = result.replaceAll(accents[i], noAccents[i]);
    }
    return result;
  }
}
