import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:jarciplas/variables/environment.dart';

class ApiService {
  final String baseUrl = Environment.apiUrl;

  // Obtener historial de compras
  Future<List<dynamic>> obtenerHistorialCompras() async {
    final response = await http.get(Uri.parse('${baseUrl}ventas'));
    return _processResponse(response);
  }

  // Obtener recomendaciones
  Future<List<dynamic>> obtenerRecomendaciones(String producto) async {
    final productoEncoded = Uri.encodeComponent(producto);
    final url = '${baseUrl}recomendar?producto=$productoEncoded';
    print('URL de recomendaciones: $url');
    final response = await http.get(Uri.parse(url));
    return _processResponse(response);
  }

  // Obtener producto por id
  Future<Map<String, dynamic>> obtenerProductoPorId(int id) async {
    final response = await http.get(Uri.parse('${baseUrl}producto/$id'));
    return _processResponse(response);
  }

  // Solicitar recuperación de contraseña
  Future<Map<String, dynamic>> solicitarRecuperacionContrasena(String email) async {
    final response = await http.post(
      Uri.parse('${baseUrl}solicitarR'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return _processResponse(response);
  }

  // Actualizar contraseña
  Future<Map<String, dynamic>> actualizarContrasena(String correo, String nuevaContrasena) async {
    final response = await http.put(
      Uri.parse('${baseUrl}actualizarcon'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'nuevaContrasena': nuevaContrasena}),
    );
    return _processResponse(response);
  }

  // Crear producto con FormData (multipart)
  Future<Map<String, dynamic>> crearProducto({
    required String nombreProducto,
    required double precio,
    required int categoriaId,
    required String descripcion,
    required int stock,
    required File imagen,
  }) async {
    final uri = Uri.parse('${baseUrl}cambios');
    final request = http.MultipartRequest('POST', uri)
      ..fields['nombre_producto'] = nombreProducto
      ..fields['precio'] = precio.toString()
      ..fields['categoria_id'] = categoriaId.toString()
      ..fields['descripcion'] = descripcion
      ..fields['stock'] = stock.toString()
      ..files.add(await http.MultipartFile.fromPath('imagen', imagen.path));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }

  // Login
  Future<Map<String, dynamic>> login(String correo, String contrasena) async {
    final response = await http.post(
      Uri.parse('${baseUrl}usuarios/iniciar_sesion'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'Correo': correo, 'Contraseña': contrasena}),
    );
    return _processResponse(response);
  }

  // Obtener productos
  Future<List<dynamic>> obtenerProductos() async {
    final response = await http.get(Uri.parse('${baseUrl}mostrar'));
    return _processResponse(response);
  }

  // Método privado para procesar la respuesta HTTP
  dynamic _processResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body;
    if (statusCode >= 200 && statusCode < 300) {
      return jsonDecode(body);
    } else {
      throw Exception('Error en la API: $statusCode - $body');
    }
  }
}
