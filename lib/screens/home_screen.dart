import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/denuncia.dart';
import '../models/evento.dart';
import '../models/promocao.dart';
import '../widgets/map_picker.dart';

enum Filtro { todos, denuncias, eventos, promocoes }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late GoogleMapController mapController;
  Filtro filtroSelecionado = Filtro.todos;

  final LatLng jauCentro = const LatLng(-22.2961, -48.5570);

  final List<Denuncia> denuncias = [];
  final List<Evento> eventos = [];
  final List<Promocao> promocoes = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InfoCity Jaú'),
        actions: [
          PopupMenuButton<Filtro>(
            icon: const Icon(Icons.filter_list),
            onSelected: (Filtro result) {
              setState(() {
                filtroSelecionado = result;
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<Filtro>>[
              const PopupMenuItem<Filtro>(
                value: Filtro.todos,
                child: Text('Mostrar Tudo'),
              ),
              const PopupMenuItem<Filtro>(
                value: Filtro.denuncias,
                child: Text('Denúncias'),
              ),
              const PopupMenuItem<Filtro>(
                value: Filtro.eventos,
                child: Text('Eventos'),
              ),
              const PopupMenuItem<Filtro>(
                value: Filtro.promocoes,
                child: Text('Promoções'),
              ),
            ],
          ),
        ],
      ),
      body: GoogleMap(
        onMapCreated: (controller) {
          mapController = controller;
        },
        initialCameraPosition: CameraPosition(
          target: jauCentro,
          zoom: 14.0,
        ),
        markers: _getMarkers(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mostrarMenuAdicionar(context);
        },
        tooltip: 'Adicionar denúncia, evento ou promoção',
        child: const Icon(Icons.add_location_alt),
      ),
    );
  }

  Set<Marker> _getMarkers() {
    Set<Marker> markers = {};

    if (filtroSelecionado == Filtro.todos || filtroSelecionado == Filtro.denuncias) {
      for (var denuncia in denuncias) {
        markers.add(
          Marker(
            markerId: MarkerId('denuncia_${denuncia.titulo}_${denuncia.latitude}_${denuncia.longitude}'),
            position: LatLng(denuncia.latitude, denuncia.longitude),
            infoWindow: InfoWindow(
              title: denuncia.titulo,
              snippet: denuncia.descricao,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );
      }
    }

    if (filtroSelecionado == Filtro.todos || filtroSelecionado == Filtro.eventos) {
      for (var evento in eventos) {
        markers.add(
          Marker(
            markerId: MarkerId('evento_${evento.titulo}_${evento.latitude}_${evento.longitude}'),
            position: LatLng(evento.latitude, evento.longitude),
            infoWindow: InfoWindow(
              title: evento.titulo,
              snippet: evento.descricao,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          ),
        );
      }
    }

    if (filtroSelecionado == Filtro.todos || filtroSelecionado == Filtro.promocoes) {
      for (var promocao in promocoes) {
        markers.add(
          Marker(
            markerId: MarkerId('promocao_${promocao.titulo}_${promocao.latitude}_${promocao.longitude}'),
            position: LatLng(promocao.latitude, promocao.longitude),
            infoWindow: InfoWindow(
              title: promocao.titulo,
              snippet: promocao.descricao,
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        );
      }
    }

    return markers;
  }

  void _mostrarMenuAdicionar(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.report),
            title: const Text('Nova Denúncia'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DenunciaScreen(
                    onAdd: (denuncia) {
                      setState(() {
                        denuncias.add(denuncia);
                      });
                    },
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Novo Evento'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventoScreen(
                    onAdd: (evento) {
                      setState(() {
                        eventos.add(evento);
                      });
                    },
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_offer),
            title: const Text('Nova Promoção'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PromocaoScreen(
                    onAdd: (promocao) {
                      setState(() {
                        promocoes.add(promocao);
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Formulário de Denúncia
class DenunciaScreen extends StatefulWidget {
  final Function(Denuncia) onAdd;
  const DenunciaScreen({super.key, required this.onAdd});

  @override
  State<DenunciaScreen> createState() => _DenunciaScreenState();
}

class _DenunciaScreenState extends State<DenunciaScreen> {
  final _formKey = GlobalKey<FormState>();
  String titulo = '';
  String descricao = '';
  LatLng? localSelecionado;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Denúncia')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Título'),
                onSaved: (value) => titulo = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe o título' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Descrição'),
                onSaved: (value) => descricao = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a descrição' : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.map),
                label: Text(localSelecionado == null
                    ? 'Escolher local no mapa'
                    : 'Local selecionado: (${localSelecionado!.latitude.toStringAsFixed(4)}, ${localSelecionado!.longitude.toStringAsFixed(4)})'),
                onPressed: () async {
                  final pos = await Navigator.push<LatLng>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MapPicker(
                        initialPosition: const LatLng(-22.2961, -48.5570),
                      ),
                    ),
                  );
                  if (pos != null) {
                    setState(() {
                      localSelecionado = pos;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate() && localSelecionado != null) {
                    _formKey.currentState!.save();
                    widget.onAdd(Denuncia(
                      titulo: titulo,
                      descricao: descricao,
                      latitude: localSelecionado!.latitude,
                      longitude: localSelecionado!.longitude,
                    ));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Adicionar'),
              ),
              if (localSelecionado == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Selecione o local no mapa!',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Formulário de Evento
class EventoScreen extends StatefulWidget {
  final Function(Evento) onAdd;
  const EventoScreen({super.key, required this.onAdd});

  @override
  State<EventoScreen> createState() => _EventoScreenState();
}

class _EventoScreenState extends State<EventoScreen> {
  final _formKey = GlobalKey<FormState>();
  String titulo = '';
  String descricao = '';
  String latitude = '';
  String longitude = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Evento')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Título'),
                onSaved: (value) => titulo = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe o título' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Descrição'),
                onSaved: (value) => descricao = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a descrição' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Latitude'),
                keyboardType: TextInputType.number,
                onSaved: (value) => latitude = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a latitude' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Longitude'),
                keyboardType: TextInputType.number,
                onSaved: (value) => longitude = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a longitude' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    widget.onAdd(Evento(
                      titulo: titulo,
                      descricao: descricao,
                      latitude: double.parse(latitude),
                      longitude: double.parse(longitude),
                    ));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Adicionar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Formulário de Promoção
class PromocaoScreen extends StatefulWidget {
  final Function(Promocao) onAdd;
  const PromocaoScreen({super.key, required this.onAdd});

  @override
  State<PromocaoScreen> createState() => _PromocaoScreenState();
}

class _PromocaoScreenState extends State<PromocaoScreen> {
  final _formKey = GlobalKey<FormState>();
  String titulo = '';
  String descricao = '';
  String latitude = '';
  String longitude = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Promoção')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Título'),
                onSaved: (value) => titulo = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe o título' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Descrição'),
                onSaved: (value) => descricao = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a descrição' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Latitude'),
                keyboardType: TextInputType.number,
                onSaved: (value) => latitude = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a latitude' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Longitude'),
                keyboardType: TextInputType.number,
                onSaved: (value) => longitude = value ?? '',
                validator: (value) => value!.isEmpty ? 'Informe a longitude' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    widget.onAdd(Promocao(
                      titulo: titulo,
                      descricao: descricao,
                      latitude: double.parse(latitude),
                      longitude: double.parse(longitude),
                    ));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Adicionar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Tela de Seleção de Local no Mapa
class MapPicker extends StatefulWidget {
  final LatLng initialPosition;
  const MapPicker({super.key, required this.initialPosition});

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker> {
  LatLng? selectedPosition;

  @override
  void initState() {
    super.initState();
    selectedPosition = widget.initialPosition;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selecione o local no mapa')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: selectedPosition!,
          zoom: 15,
        ),
        onTap: (pos) {
          setState(() {
            selectedPosition = pos;
          });
        },
        markers: selectedPosition != null
            ? {
                Marker(
                  markerId: const MarkerId('selected'),
                  position: selectedPosition!,
                ),
              }
            : {},
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pop(context, selectedPosition);
        },
        child: const Icon(Icons.check),
        tooltip: 'Confirmar local',
      ),
    );
  }
}