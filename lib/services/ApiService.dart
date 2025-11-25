import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:jarciplas/variables/environment.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  final String baseUrl = Environment.apiUrl;

  // Obtener categorías desde el backend
  Future<List<dynamic>> obtenercategorias() async {
    final response = await http.get(Uri.parse('${baseUrl}categorias'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['categorias'] ?? [];
    } else {
      throw Exception('Error al obtener categorías: ${response.statusCode}');
    }
  }

  // Obtener productos desde el backend
  Future<List<dynamic>> obtenerProductos() async {
    final response = await http.get(Uri.parse('${baseUrl}mostrar'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['productos'] ?? [];
    } else {
      throw Exception('Error al obtener productos: ${response.statusCode}');
    }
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
      ..fields['stock'] = stock.toString();

    // Determinar el content-type basado en la extensión del archivo
    String contentType = 'image/jpeg';
    final extension = imagen.path.toLowerCase();
    if (extension.endsWith('.png')) {
      contentType = 'image/png';
    } else if (extension.endsWith('.jpg') || extension.endsWith('.jpeg')) {
      contentType = 'image/jpeg';
    } else if (extension.endsWith('.gif')) {
      contentType = 'image/gif';
    } else if (extension.endsWith('.webp')) {
      contentType = 'image/webp';
    }

    request.files.add(await http.MultipartFile.fromPath(
      'imagen',
      imagen.path,
      contentType: MediaType.parse(contentType),
    ));

    print('[v0] Enviando producto: $nombreProducto, precio: $precio, categoria: $categoriaId, contentType: $contentType');
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al crear producto: ${response.statusCode} - ${response.body}');
    }
  }

  // Actualizar producto
  Future<Map<String, dynamic>> actualizarProducto({
    required int id,
    required String nombreProducto,
    required double precio,
    required int categoriaId,
    required String descripcion,
    required int stock,
    File? imagen,
  }) async {
    final uri = Uri.parse('${baseUrl}productos/$id');
    final request = http.MultipartRequest('PUT', uri)
      ..fields['nombre_producto'] = nombreProducto
      ..fields['precio'] = precio.toString()
      ..fields['categoria_id'] = categoriaId.toString()
      ..fields['descripcion'] = descripcion
      ..fields['stock'] = stock.toString();

    if (imagen != null) {
      // Determinar el content-type basado en la extensión del archivo
      String contentType = 'image/jpeg';
      final extension = imagen.path.toLowerCase();
      if (extension.endsWith('.png')) {
        contentType = 'image/png';
      } else if (extension.endsWith('.jpg') || extension.endsWith('.jpeg')) {
        contentType = 'image/jpeg';
      } else if (extension.endsWith('.gif')) {
        contentType = 'image/gif';
      } else if (extension.endsWith('.webp')) {
        contentType = 'image/webp';
      }

      request.files.add(await http.MultipartFile.fromPath(
        'imagen',
        imagen.path,
        contentType: MediaType.parse(contentType),
      ));
    }

    print('[v0] Actualizando producto ID: $id');
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al actualizar producto: ${response.statusCode} - ${response.body}');
    }
  }

  // Eliminar producto
  Future<Map<String, dynamic>> eliminarProducto(int id) async {
    final response = await http.delete(Uri.parse('${baseUrl}eliminar/$id'));
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al eliminar producto: ${response.statusCode} - ${response.body}');
    }
  }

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

  // Login
Future<Map<String, dynamic>> login(String correo, String contrasena) async {
    final url = Uri.parse('${baseUrl}usuarios/iniciar_sesion');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'Correo': correo,
        'Contraseña': contrasena,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('[v0] Login exitoso: ${data['usuario']['correo']}');
      return data;
    } else {
      final error = jsonDecode(response.body);
      throw Exception('Error: ${error['message'] ?? 'Error desconocido'}');
    }
  }

  Future<Map<String, dynamic>> loginWithGoogle(String idToken) async {
    final url = Uri.parse('${baseUrl}loginGoogle');

    print('[v0] Enviando idToken a backend...');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('[v0] Google login exitoso: ${data['usuario']['correo']}');
      return data;
    } else {
      final error = jsonDecode(response.body);
      throw Exception('Error: ${error['message'] ?? 'Error desconocido'}');
    }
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
