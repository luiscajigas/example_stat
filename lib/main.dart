import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Agenda(),
  ));
}

class Agenda extends StatefulWidget {
  @override
  _AgendaState createState() => _AgendaState();
}

class _AgendaState extends State<Agenda> {
  TextEditingController nombre = TextEditingController();

  String servicio = "Corte";
  DateTime? fecha;
  TimeOfDay? hora;

  List turnos = [];

  void guardarTurno() {
    if (nombre.text == "" || fecha == null || hora == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Faltan datos")));
      return;
    }

    String fechaTexto = "${fecha!.day}/${fecha!.month}/${fecha!.year}";
    String horaTexto = hora!.format(context);

    // verificar si ya existe ese horario
    for (var t in turnos) {
      if (t["fecha"] == fechaTexto && t["hora"] == horaTexto) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Ese horario ya está ocupado")));
        return;
      }
    }

    setState(() {
      turnos.add({
        "nombre": nombre.text,
        "servicio": servicio,
        "fecha": fechaTexto,
        "hora": horaTexto
      });

      nombre.clear();
      fecha = null;
      hora = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Agenda Peluquería"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: nombre,
              decoration: InputDecoration(
                labelText: "Nombre del cliente",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            DropdownButtonFormField(
              value: servicio,
              items: ["Corte", "Tinte", "Barba"]
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  servicio = value.toString();
                });
              },
              decoration: InputDecoration(
                labelText: "Servicio",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      DateTime? f = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );
                      if (f != null) {
                        setState(() {
                          fecha = f;
                        });
                      }
                    },
                    child: Text(fecha == null
                        ? "Fecha"
                        : "${fecha!.day}/${fecha!.month}/${fecha!.year}"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      TimeOfDay? h = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (h != null) {
                        setState(() {
                          hora = h;
                        });
                      }
                    },
                    child: Text(
                        hora == null ? "Hora" : hora!.format(context)),
                  ),
                ),
              ],
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: guardarTurno,
              child: Text("Agendar"),
            ),

            SizedBox(height: 15),

            Expanded(
              child: ListView.builder(
                itemCount: turnos.length,
                itemBuilder: (context, i) {
                  return Card(
                    child: ListTile(
                      title: Text(
                          "${turnos[i]["nombre"]} - ${turnos[i]["servicio"]}"),
                      subtitle: Text(
                          "${turnos[i]["fecha"]}  ${turnos[i]["hora"]}"),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            turnos.removeAt(i);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
