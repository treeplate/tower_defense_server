import 'dart:io';
import 'dart:async';

import 'world.dart';

void main() {
  print("Main()");
  runZoned(() {
    print("Running zoned");
    test();
  }, onError: (Object e, StackTrace st) {
    print("zone error $e, stack trace: $st");
  });
}

Future<void> test() async {
  try {
    int socketN = 0;
    Map<Socket, int> sockets = {};
    ServerSocket server =
        await ServerSocket.bind(InternetAddress.anyIPv4, 9000);
    void Function(List<List<List<int>>>) callback;
    print("Creating world...");
    World world = World(
      5,
      5,
      {
        [0, 0]: 0,
        [0, 1]: 0,
        [0, 2]: 0,
        [0, 3]: 0,
        [0, 4]: 0,
      },
      (List<List<List<int>>> x) => callback(x)
    );
    print("Created world.");
    callback =       (List<List<List<int>>> lasers) {
        for(Socket client in sockets.keys) {
             List<int> data = [world.w, world.h] +
              world.world.entries
                  .map((MapEntry<List<int>, int> item) =>
                      [0] + item.key + [item.value])
                  .fold<List<int>>(
                      [], (List<int> prev, List<int> next) => prev + next) + lasers.expand((x) => [1] + x.expand((y) => y).toList()).toList();

                    client.add([0, 0, 0, 0, 0, 0, 0, data.length] + data);

        }
      };
    print("Created callBACK");


    server.listen((Socket socket) {
      print("Got socket.");
      socketN++;
      sockets[socket] = socketN;
      print("[${sockets[socket]}] Listening:");
      callback([]);
      socket.listen((List<int> message) {
        print("[${sockets[socket]}] Got message ${message}");
          world.addTower(message);
        callback([]);
        print("[${sockets[socket]}] Sent message");
      }, onError: (Object e, StackTrace st) {
        print("[${sockets[socket]}] error, $e stack: $st");
      }, onDone: () {
        print("[${sockets[socket]}] Socket done");
        sockets.remove(socket);
        print("Socket done: removed");
      }, cancelOnError: true);
    }, onDone: () {
      print("external done");
    }, onError: (Object e, StackTrace st) {
      print("oerror: $e, stack trace: $st");
    });
    print(".listened");
  } catch (e, st) {
    print("eerror: $e, stack trace: $st");
  }
}

