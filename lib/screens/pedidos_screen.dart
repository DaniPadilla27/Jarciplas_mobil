import 'package:flutter/material.dart';

class PedidosScreen extends StatefulWidget {
  
  const PedidosScreen({Key? key}) : super(key: key);

  @override
  _PedidosScreenState createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> with TickerProviderStateMixin {
  String _selectedFiltroEstado = 'Todos';
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<String> _estados = [
    'Pendiente',
    'En Proceso',
    'Enviado',
    'Entregado',
    'Cancelado'
  ];

  final List<Map<String, dynamic>> _pedidos = [
    {
      'id': 'PED-001',
      'cliente': 'Hotel Plaza Real',
      'fecha': '2024-01-15',
      'estado': 'Pendiente',
      'total': 1250.50,
      'productos': [
        {'nombre': 'Detergente Líquido Premium', 'cantidad': 10, 'unidad': 'Litros'},
        {'nombre': 'Desinfectante Multiusos', 'cantidad': 5, 'unidad': 'Litros'},
      ],
      'direccion': 'Av. Principal 123, Centro',
      'telefono': '555-0123'
    },
    {
      'id': 'PED-002',
      'cliente': 'Restaurante El Buen Sabor',
      'fecha': '2024-01-14',
      'estado': 'En Proceso',
      'total': 890.25,
      'productos': [
        {'nombre': 'Desengrasante Industrial', 'cantidad': 8, 'unidad': 'Litros'},
        {'nombre': 'Limpiacocinas Espuma', 'cantidad': 15, 'unidad': 'Piezas'},
      ],
      'direccion': 'Calle Comercio 456, Zona Norte',
      'telefono': '555-0456'
    },
    {
      'id': 'PED-003',
      'cliente': 'Oficinas Corporativas ABC',
      'fecha': '2024-01-13',
      'estado': 'Enviado',
      'total': 675.00,
      'productos': [
        {'nombre': 'Limpiador de Vidrios', 'cantidad': 12, 'unidad': 'Litros'},
        {'nombre': 'Jabón Antibacterial', 'cantidad': 20, 'unidad': 'Piezas'},
      ],
      'direccion': 'Torre Empresarial, Piso 15',
      'telefono': '555-0789'
    },
    {
      'id': 'PED-004',
      'cliente': 'Clínica San Rafael',
      'fecha': '2024-01-12',
      'estado': 'Entregado',
      'total': 2150.75,
      'productos': [
        {'nombre': 'Cloro Concentrado', 'cantidad': 25, 'unidad': 'Litros'},
        {'nombre': 'Desinfectante Multiusos', 'cantidad': 18, 'unidad': 'Litros'},
      ],
      'direccion': 'Av. Salud 789, Sector Médico',
      'telefono': '555-0321'
    },
    {
      'id': 'PED-005',
      'cliente': 'Supermercado La Economía',
      'fecha': '2024-01-11',
      'estado': 'Entregado',
      'total': 3200.00,
      'productos': [
        {'nombre': 'Cera para Pisos', 'cantidad': 30, 'unidad': 'Litros'},
        {'nombre': 'Detergente Líquido Premium', 'cantidad': 25, 'unidad': 'Litros'},
      ],
      'direccion': 'Centro Comercial Plaza, Local 45',
      'telefono': '555-0654'
    },
    {
      'id': 'PED-006',
      'cliente': 'Escuela Primaria Benito Juárez',
      'fecha': '2024-01-10',
      'estado': 'Cancelado',
      'total': 450.00,
      'productos': [
        {'nombre': 'Jabón Antibacterial', 'cantidad': 30, 'unidad': 'Piezas'},
      ],
      'direccion': 'Colonia Educativa, Calle Niños Héroes',
      'telefono': '555-0987'
    },
    {
      'id': 'PED-007',
      'cliente': 'Gimnasio FitLife',
      'fecha': '2024-01-16',
      'estado': 'Pendiente',
      'total': 825.50,
      'productos': [
        {'nombre': 'Desinfectante Multiusos', 'cantidad': 12, 'unidad': 'Litros'},
        {'nombre': 'Limpiador de Vidrios', 'cantidad': 8, 'unidad': 'Litros'},
      ],
      'direccion': 'Zona Deportiva, Av. Fitness 321',
      'telefono': '555-0147'
    },
    {
      'id': 'PED-008',
      'cliente': 'Fábrica Textil del Norte',
      'fecha': '2024-01-09',
      'estado': 'Entregado',
      'total': 4500.00,
      'productos': [
        {'nombre': 'Desengrasante Industrial', 'cantidad': 50, 'unidad': 'Litros'},
        {'nombre': 'Detergente Líquido Premium', 'cantidad': 35, 'unidad': 'Litros'},
      ],
      'direccion': 'Parque Industrial, Nave 12',
      'telefono': '555-0258'
    }
  ];

  List<Map<String, dynamic>> get _pedidosFiltrados {
    if (_selectedFiltroEstado == 'Todos') {
      return _pedidos;
    }
    return _pedidos.where((pedido) => 
      pedido['estado'] == _selectedFiltroEstado).toList();
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'Pendiente':
        return Colors.orange;
      case 'En Proceso':
        return Colors.blue;
      case 'Enviado':
        return Colors.purple;
      case 'Entregado':
        return Color.fromARGB(255, 73, 228, 53);
      case 'Cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'Pendiente':
        return Icons.schedule;
      case 'En Proceso':
        return Icons.autorenew;
      case 'Enviado':
        return Icons.local_shipping;
      case 'Entregado':
        return Icons.check_circle;
      case 'Cancelado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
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
    super.dispose();
  }

  void _mostrarDetallesPedido(Map<String, dynamic> pedido) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.receipt_long, color: Color.fromARGB(255, 73, 228, 53)),
              SizedBox(width: 8),
              Text('Detalles del Pedido'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('ID:', pedido['id']),
                _buildDetailRow('Cliente:', pedido['cliente']),
                _buildDetailRow('Fecha:', pedido['fecha']),
                _buildDetailRow('Teléfono:', pedido['telefono']),
                _buildDetailRow('Dirección:', pedido['direccion']),
                SizedBox(height: 16),
                Text('Productos:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 8),
                ...pedido['productos'].map<Widget>((producto) => 
                  Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text('• ${producto['nombre']} - ${producto['cantidad']} ${producto['unidad']}'),
                  )
                ).toList(),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('\$${pedido['total'].toStringAsFixed(2)}', 
                           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color.fromARGB(255, 73, 228, 53))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Gestión de Pedidos',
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
                // Estadísticas rápidas
                Card(
                  elevation: 8,
                  shadowColor: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                            Icon(Icons.analytics, color: Color.fromARGB(255, 73, 228, 53), size: 28),
                            SizedBox(width: 12),
                            Text(
                              'Resumen de Pedidos',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 73, 228, 53),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard('Total', _pedidos.length.toString(), Icons.receipt_long, Colors.blue),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard('Pendientes', 
                                _pedidos.where((p) => p['estado'] == 'Pendiente').length.toString(), 
                                Icons.schedule, Colors.orange),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard('Entregados', 
                                _pedidos.where((p) => p['estado'] == 'Entregado').length.toString(), 
                                Icons.check_circle, Color.fromARGB(255, 73, 228, 53)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: 24),
                
                // Lista de pedidos
                Card(
                  elevation: 8,
                  shadowColor: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                            Icon(Icons.list_alt, color: Color.fromARGB(255, 73, 228, 53), size: 28),
                            SizedBox(width: 12),
                            Text(
                              'Lista de Pedidos',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 73, 228, 53),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        
                        // Filtro por estado
                        DropdownButtonFormField<String>(
                          value: _selectedFiltroEstado,
                          decoration: InputDecoration(
                            labelText: 'Filtrar por Estado',
                            prefixIcon: Icon(Icons.filter_list, color: Color.fromARGB(255, 73, 228, 53)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Color.fromARGB(255, 73, 228, 53), width: 2),
                            ),
                          ),
                          items: ['Todos', ..._estados].map((estado) {
                            return DropdownMenuItem(value: estado, child: Text(estado));
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedFiltroEstado = value!;
                            });
                          },
                        ),
                        SizedBox(height: 20),
                        
                        // Lista de pedidos
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _pedidosFiltrados.length,
                          itemBuilder: (context, index) {
                            final pedido = _pedidosFiltrados[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Color.fromARGB(255, 73, 228, 53).withOpacity(0.3)),
                                color: Colors.white,
                              ),
                              child: InkWell(
                                onTap: () => _mostrarDetallesPedido(pedido),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Header row
                                      Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: _getEstadoColor(pedido['estado']).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              _getEstadoIcon(pedido['estado']),
                                              color: _getEstadoColor(pedido['estado']),
                                              size: 20,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  pedido['id'],
                                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                ),
                                                Text(
                                                  pedido['cliente'],
                                                  style: TextStyle(color: Colors.grey[600]),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: _getEstadoColor(pedido['estado']),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              pedido['estado'],
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 12),
                                      // Bottom row
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                                          SizedBox(width: 4),
                                          Text(pedido['fecha'], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                          SizedBox(width: 16),
                                          Icon(Icons.shopping_cart, size: 16, color: Colors.grey[600]),
                                          SizedBox(width: 4),
                                          Text('${pedido['productos'].length} productos', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                          Spacer(),
                                          Text(
                                            '\$${pedido['total'].toStringAsFixed(2)}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color.fromARGB(255, 73, 228, 53),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
