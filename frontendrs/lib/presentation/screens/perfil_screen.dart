import 'package:flutter/material.dart';
import 'dart:io'; // Para trabajar con File (imágenes)
import 'package:http/http.dart' as http;
import 'dart:convert';

class PerfilScreen extends StatefulWidget {
  final String token;  // El token que obtuviste en el login
  final Map<String, dynamic> userData; // Datos del usuario que se logueó

  const PerfilScreen({Key? key, required this.token, required this.userData}) : super(key: key);

  @override
  _PerfilScreenState createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  File? _fotoPerfil;
  File? _fotoPortada;

  bool _isLoading = true;

  // Definir la función aquí
  ImageProvider _buildImageProvider(String? pathOrUrl) {
    // Si no hay imagen (nula o vacía), usar la imagen predeterminada
    if (pathOrUrl == null || pathOrUrl.isEmpty) {
      return const AssetImage('assets/images/default_image.png'); // Imagen predeterminada
    }

    // Si la ruta empieza con 'http' o 'https', entonces es una URL remota
    if (pathOrUrl.startsWith('http')) {
      return NetworkImage(pathOrUrl); // Imagen desde URL
    }

    // Si no es una URL, intentamos usar una ruta local
    return FileImage(File(pathOrUrl)); // Imagen desde el dispositivo local
  }
  late Map<String, dynamic> _perfilData;
   @override
  void initState() {
    super.initState();
    _perfilData = Map.from(widget.userData); 
    _cargarDatosPerfil();  }

  // Función para cargar los datos del perfil
  Future<void> _cargarDatosPerfil() async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:9000/api/perfil/me'),
      headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Content-Type': 'application/json',
      },
    );

if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final perfilApiData = responseData['perfil']; // Datos del perfil de la API
      final usuarioApiData = responseData['usuario']; // Datos del usuario de la API

      setState(() {
        // 2. Fusionar los datos de la API con los datos iniciales
        // Esto garantiza que siempre tienes los datos más actualizados del servidor
        _perfilData = {
          ..._perfilData, // Mantener datos que no vienen en el endpoint /me, pero fueron pasados
          ...perfilApiData, // Sobrescribir campos de perfil con datos de la API
          // Actualizar Nombre y Apellido desde el objeto 'usuario' de la API
          'Nombre': usuarioApiData['Nombre'],
          'Apellido': usuarioApiData['Apellido'],
        };
        
        // Actualizar las fotos a partir de la nueva data
        _fotoPerfil = _perfilData['FotoPerfil'] != null
            ? File(_perfilData['FotoPerfil'])
            : null;
        _fotoPortada = _perfilData['FotoPortada'] != null
            ? File(_perfilData['FotoPortada'])
            : null;

        _isLoading = false;
      });
    } else {
      // Si falla la API, al menos mostramos los datos que se pasaron inicialmente
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Hubo un error al cargar el perfil. Mostrando datos locales.'),
        backgroundColor: Colors.orange,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Perfil del Usuario"),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                // Foto de portada y foto de perfil
                Stack(
                  children: [
                    // Foto de portada
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: _buildImageProvider(_fotoPortada?.path),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    // Foto de perfil en la parte inferior de la foto de portada
                    Positioned(
                      top: 140,
                      left: MediaQuery.of(context).size.width / 2 - 50,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: _buildImageProvider(_fotoPerfil?.path),
                      ),
                    ),
                  ],
                ),

                // Nombre y apellido del usuario
                ListTile(
                  title: Text(
                    // **USAR _perfilData en lugar de widget.userData**
                    '${_perfilData['Nombre'] ?? 'Nombre no disponible'} ${_perfilData['Apellido'] ?? 'Apellido no disponible'}',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),

                // Contenedor con los datos del perfil
               Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // **USAR _perfilData en lugar de widget.userData en todos los _buildPerfilData**
                          _buildPerfilData("Descripción", _perfilData['Descripcion']),
                          _buildPerfilData("Pronombres", _perfilData['Pronombres']), // Añadir pronombres
                          _buildPerfilData("Fecha de Nacimiento", _perfilData['FechaNacimiento']),    
                          // Resto de los campos usando _perfilData
                          _buildPerfilData("Género", _perfilData['Genero']),
                          _buildPerfilData("Orientación Sexual", _perfilData['OrientacionSexual']),
                          _buildPerfilData("Dirección", _perfilData['Direccion']),
                          _buildPerfilData("Ciudad", _perfilData['Ciudad']),
                          _buildPerfilData("País", _perfilData['Pais']),
                          _buildPerfilData("Teléfono", _perfilData['Telefono']),
                          _buildPerfilData("Estudios", _perfilData['Estudios']),
                          _buildPerfilData("Ocupación", _perfilData['Ocupacion']),
                          _buildPerfilData("Estado de relación", _perfilData['EstadoRelacion']),
                          _buildPerfilData("Biografía", _perfilData['Biografia']),
                          _buildPerfilData("Sitio Web", _perfilData['SitioWeb']),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }


  Widget _buildPerfilData(String title, String? value) {
    return value != null && value.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              '$title: $value',
              style: TextStyle(fontSize: 16),
            ),
          )
        : const SizedBox.shrink();
  }
}