import 'dart:io';

void main(List<String> args) {
  final test1 = File('test1.txt');
  final rawInput = test1.readAsStringSync();
  final graph = parseInput(rawInput);
  print(graph);
  final result = findCenterId(graph);
  final exMat = graphToMatrix(graph);
  print(exMat);
  print(result);
  final data = File('data.txt');
  final rawData = data.readAsStringSync();
  final dataGraph = parseInput(rawData);
  final dataResult = findCenterId(dataGraph);
  print(dataResult);
  // 1609 too high
}

int coordinatesOf(int id) {
  // find out coordinate of corner
  // find requested coordinate using same border navigating method
  return 0;
}

List<List<int>> graphToMatrix(Map<int, Set<int>> graph) {
  // first find corner
  int cornerId = -1;
  for (var e in graph.entries) {
    if (e.value.length == 2) {
      cornerId = e.key;
      break;
    }
  }
  int n = 1;
  int act = cornerId;
  bool reachOtherCorner = false;
  Set<int> visited = {act};
  while (!reachOtherCorner) {
    reachOtherCorner = true;
    for (int connId in graph[act]!) {
      if (graph[connId]!.length < 4 && !visited.contains(connId)) {
        act = connId;
        visited.add(connId);
        n++;
        if (graph[connId]!.length != 2) reachOtherCorner = false;
        break;
      }
    }
  }
  act = cornerId;
  visited = {act};
  bool foundCenter = false;
  List<int> orderedIds = [act];
  while (!foundCenter) {
    Set<int> currentVisitedBorder = {act};
    bool foundAnother = true;
    while (foundAnother) {
      foundAnother = false;
      for (int connId in graph[act]!) {
        if (visited.contains(connId) || currentVisitedBorder.contains(connId))
          continue;
        int options = 0;
        for (int curr in graph[connId]!) {
          if (!visited.contains(curr)) {
            options++;
          }
        }
        if (options == 0) {
          foundCenter = true;
          act = connId;
          orderedIds.add(connId);
          break;
        }
        if (options < 4) {
          act = connId;
          foundAnother = true;
          orderedIds.add(connId);
          currentVisitedBorder.add(connId);
          break;
        }
      }
    }
    visited.addAll(currentVisitedBorder);
  }
  final List<List<int>> result = List.generate(
    n,
    (_) => List.generate(n, (_) => 0),
  );
  print(orderedIds);
  print(orderedIds.length);
  ({int i, int j}) normalCoords = (i: 0, j: 0);
  Set<({int i, int j})> visitedCoords = {};
  bool doI = false;
  bool inc = true;
  for (int k = 0; k < orderedIds.length; k++) {
    visitedCoords.add(normalCoords);
    result[normalCoords.i][normalCoords.j] = orderedIds[k];
    if (doI) {
      if (inc) {
        normalCoords = (i: normalCoords.i + 1, j: normalCoords.j);
      } else {
        normalCoords = (i: normalCoords.i - 1, j: normalCoords.j);
      }
      final next
      if (normalCoords.i >= n - 1) {}
    } else {}
  }
  return result;
}

int findCenterId(Map<int, Set<int>> graph) {
  // first find corner
  int cornerId = -1;
  for (var e in graph.entries) {
    if (e.value.length == 2) {
      cornerId = e.key;
      break;
    }
  }
  int act = cornerId;
  Set<int> visited = {act};
  bool foundCenter = false;
  while (!foundCenter) {
    Set<int> currentVisitedBorder = {act};
    bool foundAnother = true;
    while (foundAnother) {
      foundAnother = false;
      for (int connId in graph[act]!) {
        if (visited.contains(connId) || currentVisitedBorder.contains(connId))
          continue;
        int options = 0;
        for (int curr in graph[connId]!) {
          if (!visited.contains(curr)) {
            options++;
          }
        }
        if (options == 0) {
          foundCenter = true;
          act = connId;
          break;
        }
        if (options < 4) {
          act = connId;
          foundAnother = true;
          currentVisitedBorder.add(connId);
          break;
        }
      }
    }
    visited.addAll(currentVisitedBorder);
  }
  return act;
}

int findCenterIdOld(Map<int, Set<int>> graph) {
  // first find corner
  int cornerId = -1;
  for (var e in graph.entries) {
    if (e.value.length == 2) {
      cornerId = e.key;
      break;
    }
  }
  // traverse border N ~/ 2 times
  // but first find N
  int n = 1;
  int act = cornerId;
  bool reachOtherCorner = false;
  Set<int> visited = {act};
  while (!reachOtherCorner) {
    reachOtherCorner = true;
    for (int connId in graph[act]!) {
      if (graph[connId]!.length < 4 && !visited.contains(connId)) {
        act = connId;
        visited.add(connId);
        n++;
        if (graph[connId]!.length != 2) reachOtherCorner = false;
        break;
      }
    }
  }
  final int movs = n ~/ 2;
  act = cornerId;
  visited = {act};
  // move through border
  for (int i = 0; i < movs; i++) {
    for (int connId in graph[act]!) {
      if (graph[connId]!.length < 4 && !visited.contains(connId)) {
        act = connId;
        visited.add(connId);
        break;
      }
    }
  }
  // move through inner nodes
  for (int i = 0; i < movs; i++) {
    for (int connId in graph[act]!) {
      // it could move to a side instead of a straight line
      // Second approach: move through borders, then inner borders, until center
      // at most 3 connections not visited
      if (graph[connId]!.length == 4 && !visited.contains(connId)) {
        act = connId;
        visited.add(connId);
        break;
      }
    }
  }
  return act;
}

Map<int, Set<int>> parseInput(String rawInput) {
  final lines = rawInput.split('\n');
  lines.removeWhere((line) => line.isEmpty);
  final Map<int, Set<int>> nodes = {};
  for (String line in lines) {
    final int id = int.parse(line.substring(0, line.indexOf('-')).trim());
    final Set<int> connectionIds = line
        .substring(line.indexOf('-') + 1)
        .trim()
        .split(',')
        .map<int>((e) => int.parse(e.trim()))
        .toSet();
    if (!nodes.containsKey(id)) {
      nodes[id] = {};
    }
    nodes[id]!.addAll(connectionIds);
    for (int idCon in connectionIds) {
      if (!nodes.containsKey(idCon)) {
        nodes[idCon] = {};
      }
      nodes[idCon]!.add(id);
    }
  }
  return nodes;
}

class Node {
  int id;
  List<Node> connections;
  Node(this.id, this.connections);
}

// initial observations
// square grid of lights, each one connected to orthogonally adjacent lights
// a corner will always have 2 connections
// lights in the center will have 4
// lights in a border will have 3
//
// Exactly in the middle: N (side length) ~/ 2 right-down movements
// How to navigate?
// go through the borders (less than 4 connections) N ~/ 2 times
// go through inner nodes (4 connections) N ~/ 2 times
// initiating in a corner (2 connections)
