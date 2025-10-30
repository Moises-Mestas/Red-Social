import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontedrd/presentation/screens/perfil_screen.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';  // Importamos el paquete image_picker
import 'dart:io';  // Para trabajar con archivos de imagen

class DatosScreen extends StatefulWidget {
  final String token;  // El token que obtuviste en el login
  final Map<String, dynamic> userData; // <-- AÑADE ESTA LÍNEA
const DatosScreen({
    Key? key, 
    required this.token, 
    required this.userData // <-- CORRIGE EL CONSTRUCTOR
  }) : super(key: key);

  @override
  _DatosScreenState createState() => _DatosScreenState();
}

class _DatosScreenState extends State<DatosScreen> {
  final _formKey = GlobalKey<FormState>();

  final _descripcionController = TextEditingController();
  final _fotoPerfilController = TextEditingController();
  final _fotoPortadaController = TextEditingController();
  final _pronombresController = TextEditingController();
  final _fechaNacimientoController = TextEditingController();
  final _generoController = TextEditingController();
  final _orientacionSexualController = TextEditingController();
  final _direccionController = TextEditingController();
  final _ciudadController = TextEditingController();
  final _paisController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _estudiosController = TextEditingController();
  final _ocupacionController = TextEditingController();
  final _estadoRelacionController = TextEditingController();
  final _biografiaController = TextEditingController();
  final _sitioWebController = TextEditingController();

  DateTime? _fechaNacimiento;

  File? _fotoPerfil;  // Almacenaremos la foto seleccionada aquí
  File? _fotoPortada;  // Almacenaremos la foto seleccionada aquí
  final ImagePicker _picker = ImagePicker();  // Instanciamos el picker

  bool _isLoading = false;

  // Función para seleccionar una imagen
  Future<void> _seleccionarImagen(bool isFotoPerfil) async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);  // Usamos la galería como fuente

    if (pickedFile != null) {
      setState(() {
        if (isFotoPerfil) {
          _fotoPerfil = File(pickedFile.path);
        } else {
          _fotoPortada = File(pickedFile.path);
        }
      });
    }
  }

  // Función para asignar una foto predeterminada si no se selecciona ninguna
  String? _obtenerFotoUrl(bool isFotoPerfil) {
    if (isFotoPerfil && _fotoPerfil != null) {
      return _fotoPerfil!.path;  // Usamos el path de la foto seleccionada
    } else if (!isFotoPerfil && _fotoPortada != null) {
      return _fotoPortada!.path;  // Usamos el path de la foto seleccionada
    }

    // Si no hay foto, asignamos una foto predeterminada
    return 'assets/images/monika.jpg';  // Cambia esto por el path de tu imagen predeterminada
  }

  Future<void> _guardarPerfil() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final perfilData = {
      'Descripcion': _descripcionController.text.isEmpty ? null : _descripcionController.text,
      'FotoPerfil': _obtenerFotoUrl(true),  // FotoPerfil
      'FotoPortada': _obtenerFotoUrl(false),  // FotoPortada
      'Pronombres': _pronombresController.text.isEmpty ? null : _pronombresController.text,
      'FechaNacimiento': _fechaNacimiento == null ? null : _fechaNacimiento?.toIso8601String(),
      'Genero': _generoController.text.isEmpty ? null : _generoController.text,
      'OrientacionSexual': _orientacionSexualController.text.isEmpty ? null : _orientacionSexualController.text,
      'Direccion': _direccionController.text.isEmpty ? null : _direccionController.text,
      'Ciudad': _ciudadController.text.isEmpty ? null : _ciudadController.text,
      'Pais': _paisController.text.isEmpty ? null : _paisController.text,
      'Telefono': _telefonoController.text.isEmpty ? null : _telefonoController.text,
      'Estudios': _estudiosController.text.isEmpty ? null : _estudiosController.text,
      'Ocupacion': _ocupacionController.text.isEmpty ? null : _ocupacionController.text,
      'EstadoRelacion': _estadoRelacionController.text.isEmpty ? null : _estadoRelacionController.text,
      'Biografia': _biografiaController.text.isEmpty ? null : _biografiaController.text,
      'SitioWeb': _sitioWebController.text.isEmpty ? null : _sitioWebController.text,
    };

    final response = await http.post(
      Uri.parse('http://10.0.2.2:9000/api/perfil/'),
      headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Content-Type': 'application/json',
      },
      body: json.encode(perfilData),
    );

  if (response.statusCode == 200) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('¡Perfil actualizado con éxito!'),
      backgroundColor: Colors.green,
    ));
    final completeUserData = {
          ...widget.userData, // Datos del login (Nombre, Apellido, Correo, etc.)
          ...perfilData,      // Datos del formulario (Descripción, Género, etc.)
        };
    // Navegar a la pantalla de perfil después de guardar los datos
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PerfilScreen(
          token: widget.token,
          userData: perfilData,
        ),
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Hubo un error al guardar el perfil.'),
      backgroundColor: Colors.red,
    ));
  }

  setState(() {
    _isLoading = false;
  });
}
  // Función para seleccionar la fecha de nacimiento
  Future<void> _selectFechaNacimiento(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaNacimiento ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _fechaNacimiento) {
      setState(() {
        _fechaNacimiento = picked;
        _fechaNacimientoController.text = "${_fechaNacimiento!.day}/${_fechaNacimiento!.month}/${_fechaNacimiento!.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Datos del Perfil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextFormField(_descripcionController, 'Descripción'),

              // Foto de perfil
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _seleccionarImagen(true), // Foto de perfil
                    child: Text('Seleccionar Foto de Perfil'),
                  ),
                  SizedBox(width: 10),
                  _fotoPerfil == null
                      ? Image.asset(_obtenerFotoUrl(true)!, width: 50, height: 50)  // Imagen predeterminada si no se selecciona
                      : Image.file(_fotoPerfil!, width: 50, height: 50),
                ],
              ),

              // Foto de portada
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _seleccionarImagen(false), // Foto de portada
                    child: Text('Seleccionar Foto de Portada'),
                  ),
                  SizedBox(width: 10),
                  _fotoPortada == null
                      ? Image.asset(_obtenerFotoUrl(false)!, width: 50, height: 50)  // Imagen predeterminada si no se selecciona
                      : Image.file(_fotoPortada!, width: 50, height: 50),
                ],
              ),

 
              _buildTextFormField(_pronombresController, 'Pronombres'),

              // Campo para la fecha de nacimiento con selector
              GestureDetector(
                onTap: () => _selectFechaNacimiento(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _fechaNacimientoController,
                    decoration: InputDecoration(
                      labelText: 'Fecha de Nacimiento',
                      hintText: 'Selecciona una fecha',
                    ),
                  ),
                ),
              ),
              
              // Resto de los campos...
              _buildTextFormField(_generoController, 'Género'),
              _buildTextFormField(_orientacionSexualController, 'Orientación Sexual'),
              _buildTextFormField(_direccionController, 'Dirección'),
              _buildTextFormField(_ciudadController, 'Ciudad'),
              _buildTextFormField(_paisController, 'País'),
              _buildTextFormField(_telefonoController, 'Teléfono'),
              _buildTextFormField(_estudiosController, 'Estudios'),
              _buildTextFormField(_ocupacionController, 'Ocupación'),
              _buildTextFormField(_estadoRelacionController, 'Estado de relación'),
              _buildTextFormField(_biografiaController, 'Biografía'),
              _buildTextFormField(_sitioWebController, 'Sitio Web'),

              SizedBox(height: 20),
              _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _guardarPerfil,
                      child: Text('Guardar Perfil'),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        return null;  // No validación necesaria, todos los campos son opcionales
      },
    );
  }
}
