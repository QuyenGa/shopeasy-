import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/auth_service.dart';
import '../../cart/screens/cart_screen.dart';
import '../../cart/services/cart_service.dart';
import '../../home/screens/main_navigation_screen.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class ShopEasyScreen extends StatefulWidget {
  const ShopEasyScreen({super.key});

  @override
  State<ShopEasyScreen> createState() => _ShopEasyScreenState();
}

class _ShopEasyScreenState extends State<ShopEasyScreen> {
  int _selectedCategoryIndex = 0;

  // biến trạng thái api
  bool _isLoading = true;
  String? _errorMessage;
  bool _isSingleMode = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Product> _products = [];

  // danh sách danh mục
  final List<Map<String, dynamic>> _categories = const [
    {'name': 'Tất cả', 'icon': Icons.grid_view_rounded},
    {'name': 'Làm đẹp', 'icon': Icons.face_retouching_natural},
    {'name': 'Nước hoa', 'icon': Icons.spa_outlined},
    {'name': 'Nội thất', 'icon': Icons.chair_outlined},
    {'name': 'Thực phẩm', 'icon': Icons.shopping_basket_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // gọi api lấy sản phẩm
  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isSingleMode) {
        final single = await ApiService.getProductById(1);
        if (!mounted) return;
        setState(() {
          _products = [single];
          _selectedCategoryIndex = 0;
          _isLoading = false;
        });
      } else {
        final list = await ApiService.getProducts(limit: 30);
        if (!mounted) return;
        setState(() {
          _products = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = ApiService.errorMessage(e);
      });
    }
  }

  void _openProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _addToCart(Product product) {
    CartService.instance.addProduct(product);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thêm "${product.title}" vào giỏ hàng!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'XEM GIỎ',
          textColor: Colors.amberAccent,
          onPressed: () => MainNavigationScreen.switchToTab(context, 1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AuthService.isDarkMode,
      builder: (context, isDark, _) {
        final selectedCategoryName = _categories[_selectedCategoryIndex]['name'] as String;
        final filteredProducts = _products.where((p) {
          final matchCategory =
              selectedCategoryName == 'Tất cả' || p.categoryLabel == selectedCategoryName;
          final query = _searchQuery.trim().toLowerCase();
          final matchSearch = query.isEmpty || p.title.toLowerCase().contains(query);
          return matchCategory && matchSearch;
        }).toList();

        return Scaffold(
          // thanh appbar
          appBar: AppBar(
            backgroundColor: isDark ? const Color.fromARGB(255, 2, 68, 223) : const Color(0xFF0B3C7B),
            elevation: 1,
            leading: const Icon(Icons.storefront_rounded, color: Colors.white, size: 26),
            title: const Text(
              'ShopEasy',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
            actions: [
              // nút sáng tối
              IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: Colors.white,
                ),
                tooltip: isDark ? 'Chuyển sang chế độ Sáng' : 'Chuyển sang chế độ Tối',
                onPressed: AuthService.toggleTheme,
              ),
              // nút giỏ hàng
              ValueListenableBuilder<List<CartItem>>(
                valueListenable: CartService.instance.items,
                builder: (context, items, _) {
                  final count = CartService.instance.totalCount;
                  return IconButton(
                    icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color.fromARGB(255, 242, 242, 242),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: Colors.redAccent,
                      child: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 24),
                    ),
                    tooltip: 'Mở giỏ hàng',
                    onPressed: () => MainNavigationScreen.switchToTab(context, 1),
                  );
                },
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _loadProducts,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ô tìm kiếm
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isDark ? const Color.fromARGB(255, 101, 102, 132) : const Color.fromARGB(255, 255, 255, 255),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Color(0xFF1967D2), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => setState(() => _searchQuery = value),
                            decoration: const InputDecoration(
                              hintText: 'Tìm sản phẩm từ API...',
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Icon(Icons.close, size: 18),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // hàng chip danh mục
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_categories.length, (index) {
                        final cat = _categories[index];
                        final isSelected = _selectedCategoryIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedCategoryIndex = index),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF1967D2)
                                    : (isDark ? const Color(0xFF1E293B) : Colors.white),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF1967D2)
                                      : (isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFCBD7E4)),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    cat['icon'] as IconData,
                                    size: 16,
                                    color: isSelected ? Colors.white : const Color(0xFF6D8196),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    cat['name'] as String,
                                    style: TextStyle(
                                      color: isSelected
                                          ? const Color.fromARGB(255, 255, 255, 255)
                                          : (isDark ? Colors.white70 : const Color(0xFF475569)),
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // tiêu đề + nút nhiều sp / 1 sp
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department, color: Colors.deepOrange, size: 22),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _isSingleMode
                              ? '1 Sản phẩm (API)'
                              : '$selectedCategoryName (${filteredProducts.length})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _modeChip('Nhiều SP', !_isSingleMode, () {
                              if (_isSingleMode) {
                                setState(() => _isSingleMode = false);
                                _loadProducts();
                              }
                            }),
                            _modeChip('1 SP', _isSingleMode, () {
                              if (!_isSingleMode) {
                                setState(() => _isSingleMode = true);
                                _loadProducts();
                              }
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // loading / lỗi / danh sách
                  if (_isLoading)
                    const SizedBox(
                      height: 260,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Color(0xFF1967D2)),
                            SizedBox(height: 12),
                            Text('Đang tải dữ liệu từ API DummyJSON...'),
                          ],
                        ),
                      ),
                    )
                  else if (_errorMessage != null)
                    SizedBox(
                      height: 260,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wifi_off_rounded, color: Colors.redAccent, size: 48),
                            const SizedBox(height: 10),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: _loadProducts,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (filteredProducts.isEmpty)
                    const SizedBox(
                      height: 200,
                      child: Center(child: Text('Không tìm thấy sản phẩm phù hợp')),
                    )
                  else if (_isSingleMode)
                    SizedBox(
                      height: 330,
                      child: _buildProductCard(filteredProducts.first, isDark),
                    )
                  else
                    // lưới sản phẩm 
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredProducts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.63,
                      ),
                      itemBuilder: (context, index) =>
                          _buildProductCard(filteredProducts[index], isDark),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _modeChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1967D2) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: active ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // vẽ 5 sao
  Widget _buildStarRow(double rating, {double size = 13}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (rating >= index + 1) {
          return Icon(Icons.star_rounded, size: size, color: Colors.amber);
        } else if (rating >= index + 0.5) {
          return Icon(Icons.star_half_rounded, size: size, color: Colors.amber);
        } else {
          return Icon(
            Icons.star_rounded,
            size: size,
            color: Colors.grey.withValues(alpha: 0.35),
          );
        }
      }),
    );
  }

  // thẻ sản phẩm
  Widget _buildProductCard(Product product, bool isDark) {
    return InkWell(
      onTap: () => _openProductDetail(product),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color.fromARGB(255, 255, 255, 255),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD7E4),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ảnh sp
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  product.thumbnail,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(Icons.broken_image_outlined, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // tên sp
            Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.25),
            ),
            const SizedBox(height: 4),
            // 5 sao
            Row(
              children: [
                _buildStarRow(product.rating),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '${product.rating}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.discountPercentage > 0) ...[
                        Row(
                          children: [
                            // giá gốc gạch ngang
                            Flexible(
                              child: Text(
                                product.formattedOriginalPrice,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            // nhãn giảm giá
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '-${product.discountPercentage.round()}%',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                      ],
                      // giá bán
                      Text(
                        product.formattedPrice,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1967D2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // nút thêm giỏ
                InkWell(
                  onTap: () => _addToCart(product),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1967D2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_shopping_cart, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
