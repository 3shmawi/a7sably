import '../../models/form_definition.dart';
import 'graph_issue.dart';

/// Dependency graph for computed fields
class DependencyGraph {
  /// All computed field IDs
  final Set<String> computedIds;

  /// All input field IDs
  final Set<String> inputIds;

  /// Computed dependencies: computed -> set of computed it depends on
  final Map<String, Set<String>> computedDeps;

  /// Reverse dependencies: computed -> set of computed that depend on it
  final Map<String, Set<String>> reverseDeps;

  /// Input dependencies: input -> set of computed that depend on it
  final Map<String, Set<String>> inputDependents;

  /// Issues found during graph construction
  final List<GraphIssue> issues;

  /// Topological order of computed fields (null if cycle exists)
  final List<String>? topoOrder;

  const DependencyGraph({
    required this.computedIds,
    required this.inputIds,
    required this.computedDeps,
    required this.reverseDeps,
    required this.inputDependents,
    required this.issues,
    required this.topoOrder,
  });

  /// Builds dependency graph from form definition
  static DependencyGraph build(FormDefinition form) {
    final computedIds = form.computed.map((c) => c.id).toSet();
    final inputIds = form.fields.map((f) => f.id).toSet();
    final computedDeps = <String, Set<String>>{};
    final reverseDeps = <String, Set<String>>{};
    final inputDependents = <String, Set<String>>{};
    final issues = <GraphIssue>[];

    // Initialize maps
    for (final computed in form.computed) {
      computedDeps[computed.id] = {};
      reverseDeps[computed.id] = {};
    }

    // Build dependency edges
    for (final computed in form.computed) {
      for (final depId in computed.dependsOn) {
        if (computedIds.contains(depId)) {
          // Computed depends on another computed
          computedDeps[computed.id]!.add(depId);
          reverseDeps[depId]!.add(computed.id);
        } else if (inputIds.contains(depId)) {
          // Computed depends on input
          inputDependents.putIfAbsent(depId, () => {}).add(computed.id);
        } else {
          // Unknown dependency
          issues.add(GraphIssue(
            severity: GraphIssueSeverity.warning,
            message: 'Computed field "${computed.id}" depends on unknown field "$depId"',
            affectedNodes: [computed.id],
          ));
        }
      }
    }

    // Compute topological order and detect cycles
    final topoResult = _topologicalSort(computedIds, computedDeps);
    
    if (topoResult.cycles.isNotEmpty) {
      for (final cycle in topoResult.cycles) {
        issues.add(GraphIssue(
          severity: GraphIssueSeverity.error,
          message: 'Cycle detected: ${cycle.join(" → ")} → ${cycle.first}',
          affectedNodes: cycle,
        ));
      }
    }

    return DependencyGraph(
      computedIds: computedIds,
      inputIds: inputIds,
      computedDeps: computedDeps,
      reverseDeps: reverseDeps,
      inputDependents: inputDependents,
      issues: issues,
      topoOrder: topoResult.order,
    );
  }

  /// Returns all computed fields affected by a change to an input field
  Set<String> affectedByInput(String inputId) {
    final affected = <String>{};
    final queue = <String>[];

    // Start with computed fields that directly depend on this input
    final direct = inputDependents[inputId];
    if (direct != null) {
      queue.addAll(direct);
      affected.addAll(direct);
    }

    // BFS through reverse dependencies
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final dependents = reverseDeps[current];
      if (dependents != null) {
        for (final dependent in dependents) {
          if (!affected.contains(dependent)) {
            affected.add(dependent);
            queue.add(dependent);
          }
        }
      }
    }

    return affected;
  }

  /// Returns all computed fields affected by a change to a computed field
  Set<String> affectedByComputed(String computedId) {
    final affected = <String>{};
    final queue = <String>[computedId];

    // BFS through reverse dependencies
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final dependents = reverseDeps[current];
      if (dependents != null) {
        for (final dependent in dependents) {
          if (!affected.contains(dependent)) {
            affected.add(dependent);
            queue.add(dependent);
          }
        }
      }
    }

    return affected;
  }

  /// Returns true if the graph has any error-level issues
  bool get hasErrors => issues.any((issue) => issue.isError);

  /// Returns nodes involved in cycles
  Set<String> get nodesInCycles {
    final nodes = <String>{};
    for (final issue in issues) {
      if (issue.isError && issue.affectedNodes != null) {
        nodes.addAll(issue.affectedNodes!);
      }
    }
    return nodes;
  }

  /// Topological sort using Kahn's algorithm
  static _TopoResult _topologicalSort(
    Set<String> nodes,
    Map<String, Set<String>> deps,
  ) {
    // Calculate in-degrees (number of dependencies each node has)
    final inDegree = <String, int>{};
    for (final node in nodes) {
      inDegree[node] = deps[node]!.length;
    }

    // Queue of nodes with no dependencies (in-degree = 0)
    final queue = <String>[];
    for (final node in nodes) {
      if (inDegree[node] == 0) {
        queue.add(node);
      }
    }

    // Process nodes
    final order = <String>[];
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      order.add(current);

      // For each node that depends on current, reduce its in-degree
      for (final node in nodes) {
        if (deps[node]!.contains(current)) {
          inDegree[node] = inDegree[node]! - 1;
          if (inDegree[node] == 0) {
            queue.add(node);
          }
        }
      }
    }

    // Detect cycles
    final cycles = <List<String>>[];
    if (order.length < nodes.length) {
      // Nodes not in order are part of cycles
      final remaining = nodes.difference(order.toSet());
      
      // Find cycles using DFS
      final visited = <String>{};
      final recStack = <String>{};
      
      for (final node in remaining) {
        if (!visited.contains(node)) {
          final cycle = _findCycleDFS(node, deps, visited, recStack, []);
          if (cycle != null) {
            cycles.add(cycle);
          }
        }
      }
      
      return _TopoResult(order: null, cycles: cycles);
    }

    return _TopoResult(order: order, cycles: []);
  }

  /// DFS to find a cycle starting from node
  static List<String>? _findCycleDFS(
    String node,
    Map<String, Set<String>> deps,
    Set<String> visited,
    Set<String> recStack,
    List<String> path,
  ) {
    visited.add(node);
    recStack.add(node);
    path.add(node);

    for (final dep in deps[node]!) {
      if (!visited.contains(dep)) {
        final cycle = _findCycleDFS(dep, deps, visited, recStack, List.from(path));
        if (cycle != null) return cycle;
      } else if (recStack.contains(dep)) {
        // Found cycle
        final cycleStart = path.indexOf(dep);
        return path.sublist(cycleStart);
      }
    }

    recStack.remove(node);
    return null;
  }
}

class _TopoResult {
  final List<String>? order;
  final List<List<String>> cycles;

  _TopoResult({required this.order, required this.cycles});
}
