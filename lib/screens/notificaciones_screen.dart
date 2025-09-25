import 'package:flutter/material.dart';

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({Key? key}) : super(key: key);

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  String _filtroSeleccionado = 'Todas';
  
  final List<Map<String, dynamic>> _notificaciones = [
    {
      'id': 1,
      'tipo': 'Crítico',
      'titulo': 'Stock Crítico - Detergente Líquido Premium',
      'mensaje': 'Solo quedan 15 litros en inventario. Reabastecer urgentemente.',
      'producto': 'Detergente Líquido Premium',
      'stockActual': 15,
      'unidad': 'Litros',
      'fecha': DateTime.now().subtract(Duration(hours: 2)),
      'leida': false,
      'icono': Icons.warning,
      'color': Colors.red,
    },
    {
      'id': 2,
      'tipo': 'Advertencia',
      'titulo': 'Stock Bajo - Desinfectante Multiusos',
      'mensaje': 'Quedan 18 litros. Se recomienda hacer pedido pronto.',
      'producto': 'Desinfectante Multiusos',
      'stockActual': 18,
      'unidad': 'Litros',
      'fecha': DateTime.now().subtract(Duration(hours: 5)),
      'leida': false,
      'icono': Icons.info,
      'color': Colors.orange,
    },
    {
      'id': 3,
      'tipo': 'Crítico',
      'titulo': 'Stock Crítico - Limpiador de Vidrios',
      'mensaje': 'Solo quedan 12 litros en inventario. Stock crítico.',
      'producto': 'Limpiador de Vidrios',
      'stockActual': 12,
      'unidad': 'Litros',
      'fecha': DateTime.now().subtract(Duration(hours: 8)),
      'leida': true,
      'icono': Icons.warning,
      'color': Colors.red,
    },
    {
      'id': 4,
      'tipo': 'Advertencia',
      'titulo': 'Stock Bajo - Jabón Antibacterial',
      'mensaje': 'Quedan 25 piezas. Considerar reabastecimiento.',
      'producto': 'Jabón Antibacterial',
      'stockActual': 25,
      'unidad': 'Piezas',
      'fecha': DateTime.now().subtract(Duration(days: 1)),
      'leida': false,
      'icono': Icons.info,
      'color': Colors.orange,
    },
    {
      'id': 5,
      'tipo': 'Info',
      'titulo': 'Reabastecimiento Programado',
      'mensaje': 'Llegada de nuevo stock de detergentes programada para mañana.',
      'producto': 'Detergentes Varios',
      'stockActual': 0,
      'unidad': '',
      'fecha': DateTime.now().subtract(Duration(days: 2)),
      'leida': true,
      'icono': Icons.local_shipping,
      'color': Color(0xFF4be435),
    },
    {
      'id': 6,
      'tipo': 'Crítico',
      'titulo': 'Stock Crítico - Cloro Concentrado',
      'mensaje': 'Solo quedan 8 litros. Nivel crítico alcanzado.',
      'producto': 'Cloro Concentrado',
      'stockActual': 8,
      'unidad': 'Litros',
      'fecha': DateTime.now().subtract(Duration(hours: 1)),
      'leida': false,
      'icono': Icons.warning,
      'color': Colors.red,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _notificacionesFiltradas {
    if (_filtroSeleccionado == 'Todas') {
      return _notificaciones;
    }
    return _notificaciones.where((notif) => notif['tipo'] == _filtroSeleccionado).toList();
  }

  int get _notificacionesNoLeidas {
    return _notificaciones.where((notif) => !notif['leida']).length;
  }

  void _marcarComoLeida(int id) {
    setState(() {
      final index = _notificaciones.indexWhere((notif) => notif['id'] == id);
      if (index != -1) {
        _notificaciones[index]['leida'] = true;
      }
    });
  }

  void _marcarTodasComoLeidas() {
    setState(() {
      for (var notif in _notificaciones) {
        notif['leida'] = true;
      }
    });
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);
    
    if (diferencia.inMinutes < 60) {
      return 'Hace ${diferencia.inMinutes} min';
    } else if (diferencia.inHours < 24) {
      return 'Hace ${diferencia.inHours} h';
    } else {
      return 'Hace ${diferencia.inDays} días';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF4be435),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notificaciones',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: Colors.white),
            onPressed: _marcarTodasComoLeidas,
            tooltip: 'Marcar todas como leídas',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Header con estadísticas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF4be435),
                    const Color(0xFF4be435).withOpacity(0.8),
                  ],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Alertas de Stock',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildEstadistica(
                        'No Leídas',
                        _notificacionesNoLeidas.toString(),
                        Icons.mark_email_unread,
                      ),
                      _buildEstadistica(
                        'Críticas',
                        _notificaciones.where((n) => n['tipo'] == 'Crítico').length.toString(),
                        Icons.warning,
                      ),
                      _buildEstadistica(
                        'Total',
                        _notificaciones.length.toString(),
                        Icons.notifications,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Filtros
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.filter_list, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Filtrar por:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['Todas', 'Crítico', 'Advertencia', 'Info']
                            .map((filtro) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(filtro),
                                    selected: _filtroSeleccionado == filtro,
                                    onSelected: (selected) {
                                      setState(() {
                                        _filtroSeleccionado = filtro;
                                      });
                                    },
                                    selectedColor: const Color(0xFF4be435).withOpacity(0.2),
                                    checkmarkColor: const Color(0xFF4be435),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Lista de notificaciones
            Expanded(
              child: _notificacionesFiltradas.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay notificaciones',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _notificacionesFiltradas.length,
                      itemBuilder: (context, index) {
                        final notificacion = _notificacionesFiltradas[index];
                        return _buildNotificacionCard(notificacion, index);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadistica(String titulo, String valor, IconData icono) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icono, color: Colors.white, size: 24),
          const SizedBox(height: 4),
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificacionCard(Map<String, dynamic> notificacion, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: notificacion['leida']
                    ? null
                    : Border(
                        left: BorderSide(
                          color: notificacion['color'],
                          width: 4,
                        ),
                      ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _marcarComoLeida(notificacion['id']),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: notificacion['color'].withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          notificacion['icono'],
                          color: notificacion['color'],
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    notificacion['titulo'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: notificacion['leida']
                                          ? FontWeight.normal
                                          : FontWeight.bold,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ),
                                if (!notificacion['leida'])
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4be435),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notificacion['mensaje'],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (notificacion['stockActual'] > 0) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: notificacion['color'].withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Stock: ${notificacion['stockActual']} ${notificacion['unidad']}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: notificacion['color'],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  _formatearFecha(notificacion['fecha']),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
