import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/Apiservice.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({Key? key}) : super(key: key);

  @override
  _InventarioScreenState createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _searchController = TextEditingController();
  
  int? _selectedCategoriaId;
  String _selectedUnidad = 'Litros';
  String _selectedFiltroCategoria = 'Todas';
  
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  List<Map<String, dynamic>> _categorias = [];
  final List<String> _unidades = ['Litros', 'Piezas', 'Kilos'];
  
  List<Map<String, dynamic>> _productos = [];
  
  bool _isLoading = false;
  bool _isLoadingProductos = false;
  String _mensajeError = '';

  List<Map<String, dynamic>> get _productosFiltrados {
    if (_selectedFiltroCategoria == 'Todas') {
      return _productos;
    }
    return _productos.where((producto) => 
      producto['categoria'] == _selectedFiltroCategoria).toList();
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut)
    );
    _slideAnimation = Tween<Offset>(begin: Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack)
    );
    
    _fadeController.forward();
    _slideController.forward();
    
    _cargarCategorias();
    _cargarProductos();
  }

  Future<void> _cargarCategorias() async {
    try {
      print('[v0] Cargando categorías desde el backend...');
      final categorias = await _apiService.obtenercategorias();
      setState(() {
        _categorias = categorias.map((cat) => {
          'id': cat['id'],
          'nombre': cat['nombre_categoria'] ?? cat['nombre'],
        }).toList();
        
        if (_categorias.isNotEmpty && _selectedCategoriaId == null) {
          _selectedCategoriaId = _categorias[0]['id'];
        }
      });
      print('[v0] Categorías cargadas: ${_categorias.length}');
    } catch (e) {
      print('[v0] Error al cargar categorías: $e');
      setState(() {
        _mensajeError = 'Error al cargar categorías: $e';
      });
    }
  }

  Future<void> _cargarProductos() async {
    setState(() {
      _isLoadingProductos = true;
      _mensajeError = '';
    });
    
    try {
      print('[v0] Cargando productos desde el backend...');
      final productos = await _apiService.obtenerProductos();
      setState(() {
        _productos = productos.map((prod) => {
          'id': prod['id'],
          'nombre': prod['nombre_producto'] ?? prod['nombre'],
          'categoria': prod['categoria'] ?? 'Sin categoría',
          'categoria_id': prod['categoria_id'],
          'precio': _convertirADouble(prod['precio']),
          'stock': prod['stock'],
          'unidad': 'Litros',
          'descripcion': prod['descripcion'] ?? '',
          'imagen': prod['imagen'] ?? '/placeholder.svg?height=80&width=80'
        }).toList();
        _isLoadingProductos = false;
      });
      print('[v0] Productos cargados: ${_productos.length}');
    } catch (e) {
      print('[v0] Error al cargar productos: $e');
      setState(() {
        _mensajeError = 'Error al cargar productos: $e';
        _isLoadingProductos = false;
      });
    }
  }

  double _convertirADouble(dynamic valor) {
    if (valor is double) return valor;
    if (valor is int) return valor.toDouble();
    if (valor is String) {
      return double.tryParse(valor) ?? 0.0;
    }
    return 0.0;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _agregarProducto() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        setState(() {
          _mensajeError = 'La imagen es obligatoria';
        });
        return;
      }
      
      if (_selectedCategoriaId == null) {
        setState(() {
          _mensajeError = 'Seleccione una categoría';
        });
        return;
      }

      setState(() {
        _isLoading = true;
        _mensajeError = '';
      });

      try {
        print('[v0] Creando producto en el backend...');
        await _apiService.crearProducto(
          nombreProducto: _nombreController.text,
          precio: double.parse(_precioController.text),
          categoriaId: _selectedCategoriaId!,
          descripcion: _descripcionController.text.isEmpty ? 'Producto agregado recientemente' : _descripcionController.text,
          stock: int.parse(_stockController.text),
          imagen: _selectedImage!,
        );
        
        _nombreController.clear();
        _descripcionController.clear();
        _precioController.clear();
        _stockController.clear();
        _selectedImage = null;
        
        // Recargar productos
        await _cargarProductos();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Producto agregado exitosamente'),
              backgroundColor: Color.fromARGB(255, 73, 228, 53),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        print('[v0] Error al agregar producto: $e');
        setState(() {
          _mensajeError = 'Error al agregar producto: $e';
        });
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _editarProducto(int index) {
    final producto = _productos[index];
    _nombreController.text = producto['nombre'];
    _descripcionController.text = producto['descripcion'];
    _precioController.text = producto['precio'].toString();
    _stockController.text = producto['stock'].toString();
    _selectedCategoriaId = producto['categoria_id'];
    _selectedUnidad = producto['unidad'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.edit, color: Color.fromARGB(255, 73, 228, 53)),
                  SizedBox(width: 8),
                  Text('Editar Producto'),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _nombreController,
                        decoration: InputDecoration(
                          labelText: 'Nombre del Producto',
                          prefixIcon: Icon(Icons.local_car_wash, color: Color.fromARGB(255, 73, 228, 53)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'Ingrese nombre' : null,
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _descripcionController,
                        decoration: InputDecoration(
                          labelText: 'Descripción',
                          prefixIcon: Icon(Icons.description, color: Color.fromARGB(255, 73, 228, 53)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _selectedCategoriaId,
                        decoration: InputDecoration(
                          labelText: 'Categoría',
                          prefixIcon: Icon(Icons.category, color: Color.fromARGB(255, 73, 228, 53)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        // ...existing code...
items: _categorias.map<DropdownMenuItem<int>>((categoria) => DropdownMenuItem<int>(
  value: categoria['id'] as int,
  child: Text(categoria['nombre']),
)).toList(),
// ...existing code...
                        onChanged: (value) => setDialogState(() => _selectedCategoriaId = value),
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _precioController,
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                labelText: 'Precio (\$)',
                                prefixIcon: Icon(Icons.attach_money, color: Color.fromARGB(255, 73, 228, 53)),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (value) => double.tryParse(value ?? '') == null ? 'Precio inválido' : null,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _stockController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Stock',
                                prefixIcon: Icon(Icons.inventory, color: Color.fromARGB(255, 73, 228, 53)),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              validator: (value) => int.tryParse(value ?? '') == null ? 'Stock inválido' : null,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedUnidad,
                        decoration: InputDecoration(
                          labelText: 'Unidad de Medida',
                          prefixIcon: Icon(Icons.straighten, color: Color.fromARGB(255, 73, 228, 53)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _unidades.map((unidad) => DropdownMenuItem(value: unidad, child: Text(unidad))).toList(),
                        onChanged: (value) => setDialogState(() => _selectedUnidad = value!),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate() && _selectedCategoriaId != null) {
                      try {
                        print('[v0] Actualizando producto ID: ${producto['id']}');
                        await _apiService.actualizarProducto(
                          id: producto['id'],
                          nombreProducto: _nombreController.text,
                          precio: double.parse(_precioController.text),
                          categoriaId: _selectedCategoriaId!,
                          descripcion: _descripcionController.text,
                          stock: int.parse(_stockController.text),
                          imagen: _selectedImage,
                        );
                        
                        Navigator.of(context).pop();
                        await _cargarProductos();
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Producto actualizado exitosamente'),
                              backgroundColor: Color.fromARGB(255, 73, 228, 53),
                            ),
                          );
                        }
                      } catch (e) {
                        print('[v0] Error al actualizar producto: $e');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error al actualizar: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Color.fromARGB(255, 73, 228, 53)),
                  child: Text('Guardar', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _eliminarProducto(int index) {
    final producto = _productos[index];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 8),
              Text('Confirmar Eliminación'),
            ],
          ),
          content: Text('¿Está seguro de que desea eliminar "${producto['nombre']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  print('[v0] Eliminando producto ID: ${producto['id']}');
                  await _apiService.eliminarProducto(producto['id']);
                  
                  Navigator.of(context).pop();
                  await _cargarProductos();
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Producto eliminado exitosamente'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } catch (e) {
                  print('[v0] Error al eliminar producto: $e');
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error al eliminar: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Eliminar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Gestión de Inventario',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Color.fromARGB(255, 73, 228, 53),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_mensajeError.isNotEmpty)
                  Container(
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _mensajeError,
                            style: TextStyle(color: Colors.red.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Formulario para agregar producto
                Card(
                  elevation: 8,
                  shadowColor: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          Color.fromARGB(255, 73, 228, 53).withOpacity(0.05),
                        ],
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.add_box,
                                color: Color.fromARGB(255, 73, 228, 53),
                                size: 28,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Agregar Nuevo Producto',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color.fromARGB(255, 73, 228, 53),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              height: 120,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                                borderRadius: BorderRadius.circular(12),
                                color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.05),
                              ),
                              child: _selectedImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_a_photo, size: 40, color: Color.fromARGB(255, 73, 228, 53)),
                                        SizedBox(height: 8),
                                        Text('Seleccionar Imagen del Producto', style: TextStyle(color: Color.fromARGB(255, 73, 228, 53))),
                                      ],
                                    ),
                            ),
                          ),
                          SizedBox(height: 16),
                          
                          // Nombre del producto
                          TextFormField(
                            controller: _nombreController,
                            decoration: InputDecoration(
                              labelText: 'Nombre del Producto',
                              prefixIcon: Icon(Icons.local_car_wash, color: Color.fromARGB(255, 73, 228, 53)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Por favor ingrese el nombre del producto';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16),
                          
                          TextFormField(
                            controller: _descripcionController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: 'Descripción',
                              prefixIcon: Icon(Icons.description, color: Color.fromARGB(255, 73, 228, 53)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                          
                          DropdownButtonFormField<int>(
                            value: _selectedCategoriaId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Categoría',
                              prefixIcon: Icon(Icons.category, color: Color.fromARGB(255, 73, 228, 53)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                              ),
                            ),
                            items: _categorias.map((categoria) {
                              return DropdownMenuItem<int>(
                                value: categoria['id'],
                                child: Text(
                                  categoria['nombre'],
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategoriaId = value;
                              });
                            },
                          ),
                          SizedBox(height: 16),
                          
                          // Precio y Stock en fila
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _precioController,
                                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    labelText: 'Precio (\$)',
                                    prefixIcon: Icon(Icons.attach_money, color: Color.fromARGB(255, 73, 228, 53)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Ingrese precio';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Precio inválido';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _stockController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'Stock',
                                    prefixIcon: Icon(Icons.inventory, color: Color.fromARGB(255, 73, 228, 53)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Ingrese stock';
                                    }
                                    if (int.tryParse(value) == null) {
                                      return 'Stock inválido';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          
                          // Unidad de medida
                          DropdownButtonFormField<String>(
                            value: _selectedUnidad,
                            decoration: InputDecoration(
                              labelText: 'Unidad de Medida',
                              prefixIcon: Icon(Icons.straighten, color: Color.fromARGB(255, 73, 228, 53)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                              ),
                            ),
                            items: _unidades.map((unidad) {
                              return DropdownMenuItem(
                                value: unidad,
                                child: Text(unidad),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedUnidad = value!;
                              });
                            },
                          ),
                          SizedBox(height: 24),
                          
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _agregarProducto,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color.fromARGB(255, 73, 228, 53),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: _isLoading
                                  ? CircularProgressIndicator(color: Colors.white)
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add, color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                          'Agregar Producto',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 24),
                
                // Lista de productos
                Card(
                  elevation: 8,
                  shadowColor: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          Color.fromARGB(255, 73, 228, 53).withOpacity(0.05),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.inventory_2,
                              color: Color.fromARGB(255, 73, 228, 53),
                              size: 28,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Productos en Inventario',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 73, 228, 53),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // Filtro por categoría
                        DropdownButtonFormField<String>(
                          value: _selectedFiltroCategoria,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Filtrar por Categoría',
                            prefixIcon: Icon(Icons.filter_list, color: Color.fromARGB(255, 73, 228, 53)),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                            ),
                          ),
                          items: ['Todas', ..._categorias.map((c) => c['nombre'] as String)].map((categoria) {
                            return DropdownMenuItem(
                              value: categoria,
                              child: Text(
                                categoria,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedFiltroCategoria = value!;
                            });
                          },
                        ),
                        SizedBox(height: 20),
                        
                        _isLoadingProductos
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32),
                                  child: CircularProgressIndicator(
                                    color: Color.fromARGB(255, 73, 228, 53),
                                  ),
                                ),
                              )
                            : _productos.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(32),
                                      child: Text(
                                        'No hay productos en el inventario',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: _productosFiltrados.length,
                                    itemBuilder: (context, index) {
                                      final producto = _productosFiltrados[index];
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 12),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3),
                                          ),
                                          color: Colors.white,
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              // Header row with image, title and price
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    width: 60,
                                                    height: 60,
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3)),
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: producto['imagen'].toString().startsWith('http')
                                                          ? Image.network(
                                                              producto['imagen'],
                                                              fit: BoxFit.cover,
                                                              errorBuilder: (context, error, stackTrace) => Icon(Icons.local_car_wash, color: Color.fromARGB(255, 73, 228, 53)),
                                                            )
                                                          : Icon(Icons.local_car_wash, color: Color.fromARGB(255, 73, 228, 53)),
                                                    ),
                                                  ),
                                                  SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          producto['nombre'],
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        SizedBox(height: 4),
                                                        Text(
                                                          producto['descripcion'],
                                                          style: TextStyle(color: Colors.grey[600]),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: Color.fromARGB(255, 73, 228, 53),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      '\$${producto['precio'].toStringAsFixed(2)}',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 12),
                                              // Bottom row with category, stock and action buttons
                                              Row(
                                                children: [
                                                  Flexible(
                                                    flex: 3,
                                                    child: Container(
                                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.1),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Text(
                                                        producto['categoria'],
                                                        style: TextStyle(
                                                          color: Color.fromARGB(255, 73, 228, 53),
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 8),
                                                  Flexible(
                                                    flex: 2,
                                                    child: Text(
                                                      'Stock: ${producto['stock']}',
                                                      style: TextStyle(
                                                        color: Colors.grey[700],
                                                        fontSize: 11,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    onPressed: () => _editarProducto(index),
                                                    icon: Icon(Icons.edit, color: Color.fromARGB(255, 73, 228, 53), size: 20),
                                                    tooltip: 'Editar',
                                                    padding: EdgeInsets.all(8),
                                                    constraints: BoxConstraints(),
                                                  ),
                                                  IconButton(
                                                    onPressed: () => _eliminarProducto(index),
                                                    icon: Icon(Icons.delete, color: Colors.red, size: 20),
                                                    tooltip: 'Eliminar',
                                                    padding: EdgeInsets.all(8),
                                                    constraints: BoxConstraints(),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
