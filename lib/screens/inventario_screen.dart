import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({Key? key}) : super(key: key);

  @override
  _InventarioScreenState createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _searchController = TextEditingController();
  
  String _selectedCategoria = 'Detergentes';
  String _selectedUnidad = 'Litros';
  String _selectedFiltroCategoria = 'Todas';
  
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<String> _categorias = [
    'Detergentes',
    'Desinfectantes',
    'Limpiadores Multiusos',
    'Productos para Baño',
    'Productos para Cocina',
    'Ceras y Abrillantadores',
    'Productos Industriales'
  ];

  final List<String> _unidades = ['Litros', 'Piezas', 'Kilos'];
  
  List<Map<String, dynamic>> _productos = [
    {
      'id': 1,
      'nombre': 'Detergente Líquido Premium',
      'categoria': 'Detergentes',
      'precio': 45.50,
      'stock': 120,
      'unidad': 'Litros',
      'descripcion': 'Detergente concentrado para ropa',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 2,
      'nombre': 'Desinfectante Multiusos',
      'categoria': 'Desinfectantes',
      'precio': 32.00,
      'stock': 85,
      'unidad': 'Litros',
      'descripcion': 'Elimina 99.9% de gérmenes',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 3,
      'nombre': 'Limpiador de Vidrios',
      'categoria': 'Limpiadores Multiusos',
      'precio': 28.75,
      'stock': 95,
      'unidad': 'Litros',
      'descripcion': 'Sin rayas, brillo perfecto',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 4,
      'nombre': 'Jabón Antibacterial',
      'categoria': 'Productos para Baño',
      'precio': 15.25,
      'stock': 200,
      'unidad': 'Piezas',
      'descripcion': 'Protección y suavidad',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 5,
      'nombre': 'Desengrasante Industrial',
      'categoria': 'Productos Industriales',
      'precio': 89.99,
      'stock': 45,
      'unidad': 'Litros',
      'descripcion': 'Para uso industrial pesado',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 6,
      'nombre': 'Cera para Pisos',
      'categoria': 'Ceras y Abrillantadores',
      'precio': 55.00,
      'stock': 60,
      'unidad': 'Litros',
      'descripcion': 'Brillo duradero y protección',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 7,
      'nombre': 'Limpiacocinas Espuma',
      'categoria': 'Productos para Cocina',
      'precio': 22.50,
      'stock': 110,
      'unidad': 'Piezas',
      'descripcion': 'Elimina grasa al instante',
      'imagen': '/placeholder.svg?height=80&width=80'
    },
    {
      'id': 8,
      'nombre': 'Cloro Concentrado',
      'categoria': 'Desinfectantes',
      'precio': 18.00,
      'stock': 150,
      'unidad': 'Litros',
      'descripcion': 'Desinfección profunda',
      'imagen': '/placeholder.svg?height=80&width=80'
    }
  ];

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
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _nombreController.dispose();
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

  void _agregarProducto() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _productos.add({
          'id': _productos.length + 1,
          'nombre': _nombreController.text,
          'categoria': _selectedCategoria,
          'precio': double.parse(_precioController.text),
          'stock': int.parse(_stockController.text),
          'unidad': _selectedUnidad,
          'descripcion': 'Producto agregado recientemente',
          'imagen': _selectedImage?.path ?? '/placeholder.svg?height=80&width=80'
        });
      });
      
      _nombreController.clear();
      _precioController.clear();
      _stockController.clear();
      _selectedImage = null;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Producto agregado exitosamente'),
          backgroundColor: Color.fromARGB(255, 73, 228, 53),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _editarProducto(int index) {
    final producto = _productos[index];
    _nombreController.text = producto['nombre'];
    _precioController.text = producto['precio'].toString();
    _stockController.text = producto['stock'].toString();
    _selectedCategoria = producto['categoria'];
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
                      DropdownButtonFormField<String>(
                        value: _selectedCategoria,
                        decoration: InputDecoration(
                          labelText: 'Categoría',
                          prefixIcon: Icon(Icons.category, color: Color.fromARGB(255, 73, 228, 53)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _categorias.map((categoria) => DropdownMenuItem(value: categoria, child: Text(categoria))).toList(),
                        onChanged: (value) => setDialogState(() => _selectedCategoria = value!),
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
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      setState(() {
                        _productos[index] = {
                          ..._productos[index],
                          'nombre': _nombreController.text,
                          'categoria': _selectedCategoria,
                          'precio': double.parse(_precioController.text),
                          'stock': int.parse(_stockController.text),
                          'unidad': _selectedUnidad,
                        };
                      });
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Producto actualizado exitosamente'),
                          backgroundColor: Color.fromARGB(255, 73, 228, 53),
                        ),
                      );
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
          content: Text('¿Está seguro de que desea eliminar "${_productos[index]['nombre']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _productos.removeAt(index);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Producto eliminado exitosamente'),
                    backgroundColor: Colors.red,
                  ),
                );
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
                          
                          // Categoría
                          DropdownButtonFormField<String>(
                            value: _selectedCategoria,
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
                              return DropdownMenuItem(
                                value: categoria,
                                child: Text(categoria),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategoria = value!;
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
                          
                          // Botón agregar
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _agregarProducto,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color.fromARGB(255, 73, 228, 53),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: Row(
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
                          items: ['Todas', ..._categorias].map((categoria) {
                            return DropdownMenuItem(
                              value: categoria,
                              child: Text(categoria),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedFiltroCategoria = value!;
                            });
                          },
                        ),
                        SizedBox(height: 20),
                        
                        // Lista de productos
                        ListView.builder(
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
                                            child: producto['imagen'].toString().startsWith('/placeholder')
                                                ? Image.network(producto['imagen'], fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.local_car_wash, color: Color.fromARGB(255, 73, 228, 53)))
                                                : Image.file(File(producto['imagen']), fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.local_car_wash, color: Color.fromARGB(255, 73, 228, 53))),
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
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            producto['categoria'],
                                            style: TextStyle(
                                              color: Color.fromARGB(255, 73, 228, 53),
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Stock: ${producto['stock']} ${producto['unidad']}',
                                            style: TextStyle(
                                              color: Colors.grey[700],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => _editarProducto(index),
                                          icon: Icon(Icons.edit, color: Color.fromARGB(255, 73, 228, 53)),
                                          tooltip: 'Editar',
                                        ),
                                        IconButton(
                                          onPressed: () => _eliminarProducto(index),
                                          icon: Icon(Icons.delete, color: Colors.red),
                                          tooltip: 'Eliminar',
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
