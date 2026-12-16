import 'package:flutter/material.dart';
import '../../home/screens/main_navigation_screen.dart';
import '../../product/models/product.dart';
import '../services/cart_service.dart';

// model món trong giỏ
class CartItem {
  final String id;
  final String name;
  final int price;
  final String imagePath;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.imagePath,
    this.quantity = 1,
  });
}

// màn hình giỏ hàng
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<CartItem> _items;

  // mức freeship 500k, phí ship 30k
  static const int freeShippingThreshold = 500000;
  static const int standardShippingFee = 30000;

  @override
  void initState() {
    super.initState();
    _items = List.from(CartService.instance.items.value);
    CartService.instance.items.addListener(_onGlobalCartChanged);
  }

  @override
  void dispose() {
    CartService.instance.items.removeListener(_onGlobalCartChanged);
    super.dispose();
  }

  void _onGlobalCartChanged() {
    if (!mounted) return;
    setState(() {
      _items = List.from(CartService.instance.items.value);
    });
  }

  // báo giỏ hàng thay đổi
  void _notifyCartChanged() {
    CartService.instance.items.value = List.from(_items);
  }

  // tạm tính
  int get subtotal {
    return _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  // phí ship
  int get shippingFee {
    if (_items.isEmpty) return 0;
    return subtotal >= freeShippingThreshold ? 0 : standardShippingFee;
  }

  // tổng tiền
  int get total {
    if (_items.isEmpty) return 0;
    return subtotal + shippingFee;
  }

  // tăng số lượng
  void _increaseQuantity(int index) {
    setState(() {
      _items[index].quantity++;
    });
    _notifyCartChanged();
  }

  // giảm số lượng
  void _decreaseQuantity(int index) {
    if (_items[index].quantity > 1) {
      setState(() {
        _items[index].quantity--;
      });
      _notifyCartChanged();
    } else {
      _deleteItem(index);
    }
  }

  // xóa món và hoàn tác
  void _deleteItem(int index) {
    final deletedItem = _items[index];
    final deletedIndex = index;

    setState(() {
      _items.removeAt(index);
    });
    _notifyCartChanged();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${deletedItem.name}" khỏi giỏ hàng'),
        duration: const Duration(seconds: 5),
        persist: false,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'HOÀN TÁC',
          textColor: Colors.amberAccent,
          onPressed: () {
            if (!mounted) return;
            setState(() {
              _items.insert(deletedIndex.clamp(0, _items.length), deletedItem);
            });
            _notifyCartChanged();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      // thanh appbar giỏ hàng
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B3C7B),
        elevation: 1,
        leading: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 24),
        title: Row(
          children: [
            const Text(
              'GIỎ HÀNG',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.5,
              ),
            ),
            if (_items.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_items.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),

      // thân trang
      body: _items.isEmpty ? _buildEmptyCart() : _buildCartContent(),
    );
  }

  // màn hình giỏ trống
  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF1967D2).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.remove_shopping_cart_outlined,
                size: 72,
                color: Color(0xFF1967D2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Giỏ hàng của bạn đang trống',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy khám phá thêm hàng ngàn sản phẩm tuyệt vời tại ShopEasy nhé!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => MainNavigationScreen.switchToTab(context, 0),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1967D2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.shopping_bag_outlined, size: 20),
              label: const Text(
                'Tiếp tục mua sắm',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // nội dung giỏ hàng
  Widget _buildCartContent() {
    return Column(
      children: [
        // thanh báo freeship
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: subtotal >= freeShippingThreshold
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFFFF8E1),
          child: Row(
            children: [
              Icon(
                subtotal >= freeShippingThreshold
                    ? Icons.check_circle_outline
                    : Icons.local_shipping_outlined,
                size: 18,
                color: subtotal >= freeShippingThreshold
                    ? Colors.green[700]
                    : Colors.amber[900],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  subtotal >= freeShippingThreshold
                      ? 'Đơn hàng đủ điều kiện MIỄN PHÍ VẬN CHUYỂN!'
                      : 'Mua thêm ${Product.formatVnd(freeShippingThreshold - subtotal)} để được MIỄN PHÍ VẬN CHUYỂN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: subtotal >= freeShippingThreshold
                        ? Colors.green[800]
                        : Colors.amber[900],
                  ),
                ),
              ),
            ],
          ),
        ),

        // danh sách món trong giỏ
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];

              // vuốt sang trái để xóa
              return Dismissible(
                key: Key(item.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red[600],
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(Icons.delete_outline, color: Colors.white, size: 28),
                      SizedBox(width: 6),
                      Text(
                        'Xóa',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                onDismissed: (direction) {
                  _deleteItem(index);
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ảnh món hàng
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 68,
                            height: 68,
                            child: _buildItemImage(item.imagePath),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // tên sp và giá
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                Product.formatVnd(item.price),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1967D2),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // tăng giảm số lượng
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  item.quantity == 1
                                      ? Icons.delete_outline
                                      : Icons.remove,
                                  size: 16,
                                  color: item.quantity == 1
                                      ? Colors.red[600]
                                      : const Color(0xFF334155),
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                tooltip: item.quantity == 1
                                    ? 'Xóa sản phẩm'
                                    : 'Giảm số lượng',
                                onPressed: () => _decreaseQuantity(index),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  size: 16,
                                  color: Color(0xFF334155),
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: EdgeInsets.zero,
                                tooltip: 'Tăng số lượng',
                                onPressed: () => _increaseQuantity(index),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // bảng tính tổng tiền
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // tạm tính
              Row(
                children: [
                  const Text(
                    'Tạm tính',
                    style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                  ),
                  const Spacer(),
                  Text(
                    Product.formatVnd(subtotal),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // phí vận chuyển
              Row(
                children: [
                  const Text(
                    'Phí vận chuyển',
                    style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                  ),
                  const Spacer(),
                  if (shippingFee == 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Miễn phí',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                    )
                  else
                    Text(
                      Product.formatVnd(shippingFee),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                ],
              ),

              const Divider(height: 20, thickness: 1, color: Color(0xFFE2E8F0)),

              // tổng cộng
              Row(
                children: [
                  const Text(
                    'Tổng cộng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    Product.formatVnd(total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1967D2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // nút thanh toán
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final orderTotal = Product.formatVnd(total);
                    CartService.instance.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Đặt hàng thành công tổng trị giá $orderTotal!',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1967D2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 1,
                  ),
                  child: const Text(
                    'Thanh toán',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // load ảnh món hàng
  Widget _buildItemImage(String path) {
    return Image.network(
      path,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(Icons.shopping_bag_outlined, color: Color(0xFF94A3B8), size: 28),
      ),
    );
  }
}
