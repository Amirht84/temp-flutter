
import 'dart:math';

class ShotSolution {
  const ShotSolution({
    required this.speed,
    required this.rpm,
    required this.horizontalAngle,
    required this.verticalAngle,
  });

  // Initial ball speed (m/s)
  final double speed;

  // Required RPM of both wheels
  final double rpm;

  // Yaw (degrees)
  final double horizontalAngle;

  // Elevation (degrees)
  final double verticalAngle;
}

class _Evaluation {
  const _Evaluation({
    required this.heightError,
  });

  final double heightError;
}

class TennisShotCalculator {
  // -------------------------
  // Court dimensions (meters)
  // -------------------------

  static const double courtWidth = 10.97;
  static const double courtLength = 23.77;

  static const double singlesWidth = 8.23;
  static const double alleyWidth =
      (courtWidth - singlesWidth) / 2;

  static const double netY = courtLength / 2;

  // Robot position
  static const double robotX = courtWidth / 2;
  static const double robotY = 0.0;

  // -------------------------
  // Ball parameters
  // -------------------------

  static const double ballMass = 0.0577;
  static const double ballDiameter = 0.067;
  static const double ballRadius = ballDiameter / 2;

  static const double dragCoefficient = 0.51;
  static const double airDensity = 1.225;
  static const double gravity = 9.81;

  static const double ballArea =
      pi * ballRadius * ballRadius;

  // -------------------------
  // Launcher parameters
  // -------------------------

  static const double wheelRadius = 0.135;
  static const double transferFactor = 0.9;

  static const double maxRpm = 3450;

  static const double minElevation = 10;
  static const double maxElevation = 50;

  static const double minYaw = -45;
  static const double maxYaw = 45;

  static const double launchHeight = 0.30;
  static const double targetHeight = 1.0;

  static const double netCenterHeight = 0.914;
  static const double netSideHeight = 1.07;

  // Numerical integration
  static const double dt = 0.005;

  static const double speedStep = 0.25;
  static const double angleStep = 0.5;

  static const double maxSimulationTime = 5.0;

  static final double maxSpeed =
      maxRpm *
      2 * pi / 60 *
      wheelRadius *
      transferFactor;

  static final double dragFactor =
      0.5 *
      airDensity *
      dragCoefficient *
      ballArea /
      ballMass;

  // -------------------------
  // Zone coordinates
  // -------------------------

  static final Map<int, Point<double>> zoneCenters = {
    // Left doubles alley
    1: Point(0.685, 22.39875),
    7: Point(0.685, 19.65625),
    13: Point(0.685, 15.085),

    // No-man's-land
    2: Point(2.39875, 22.39875),
    3: Point(4.45625, 22.39875),
    4: Point(6.51375, 22.39875),
    5: Point(8.57125, 22.39875),

    8: Point(2.39875, 19.65625),
    9: Point(4.45625, 19.65625),
    10: Point(6.51375, 19.65625),
    11: Point(8.57125, 19.65625),

    // Right doubles alley
    6: Point(10.285, 22.39875),
    12: Point(10.285, 19.65625),
    18: Point(10.285, 15.085),

    // Service courts
    14: Point(2.39875, 15.085),
    15: Point(4.45625, 15.085),
    16: Point(6.51375, 15.085),
    17: Point(8.57125, 15.085),
  };

  // -------------------------
  // Public function
  // -------------------------

  static ShotSolution? calculateShot(int zone) {
    final target = zoneCenters[zone];

    if (target == null) {
      throw ArgumentError('Invalid zone: $zone');
    }

    final dx = target.x - robotX;
    final dy = target.y - robotY;

    final horizontalDistance = sqrt(dx * dx + dy * dy);

    final yaw = atan2(dx, dy) * 180 / pi;

    if (yaw < minYaw || yaw > maxYaw) {
      return null;
    }

    // Find all feasible launch speeds.
    double? minValidSpeed;
    double? maxValidSpeed;

    for (double speed = speedStep;
        speed <= maxSpeed;
        speed += speedStep) {
      final angles = _findValidAngles(
        speed,
        yaw,
        target,
      );

      if (angles.isNotEmpty) {
        minValidSpeed ??= speed;
        maxValidSpeed = speed;
      }
    }

    if (minValidSpeed == null || maxValidSpeed == null) {
      return null;
    }

    // Select arithmetic mean of minimum and maximum speeds.
    final selectedSpeed =
        (minValidSpeed + maxValidSpeed) / 2;

    // Find corresponding elevation angles.
    final angles = _findValidAngles(
      selectedSpeed,
      yaw,
      target,
    );

    if (angles.isEmpty) {
      return null;
    }

    // If multiple angles exist, select the smaller one.
    final selectedAngle = angles.reduce(min);

    // Convert ball speed to wheel RPM.
    final rpm = selectedSpeed /
        (transferFactor * wheelRadius) *
        60 / (2 * pi);

    return ShotSolution(
      speed: selectedSpeed,
      rpm: rpm,
      horizontalAngle: yaw,
      verticalAngle: selectedAngle,
    );
  }

  // -------------------------
  // Find valid elevation angles
  // -------------------------

  static List<double> _findValidAngles(
    double speed,
    double yaw,
    Point<double> target,
  ) {
    final results = <double>[];

    double? previousAngle;
    _Evaluation? previousEvaluation;

    for (double angle = minElevation;
        angle <= maxElevation;
        angle += angleStep) {
      final evaluation = _evaluate(
        speed,
        angle,
        yaw,
        target,
      );

      if (evaluation != null) {
        final error = evaluation.heightError;

        if (error.abs() < 0.002) {
          results.add(angle);
        }

        if (previousEvaluation != null &&
            previousAngle != null &&
            previousEvaluation.heightError * error < 0) {
          final root = _bisectAngle(
            speed,
            yaw,
            target,
            previousAngle,
            angle,
            previousEvaluation.heightError,
            error,
          );

          if (root != null) {
            results.add(root);
          }
        }
      }

      previousAngle = angle;
      previousEvaluation = evaluation;
    }

    return results;
  }

  // -------------------------
  // Refine elevation using bisection
  // -------------------------

  static double? _bisectAngle(
    double speed,
    double yaw,
    Point<double> target,
    double low,
    double high,
    double lowError,
    double highError,
  ) {
    for (int i = 0; i < 20; i++) {
      final mid = (low + high) / 2;

      final evaluation = _evaluate(
        speed,
        mid,
        yaw,
        target,
      );

      if (evaluation == null) {
        return null;
      }

      final error = evaluation.heightError;

      if (error.abs() < 0.0001) {
        return mid;
      }

      if (lowError * error <= 0) {
        high = mid;
        highError = error;
      } else {
        low = mid;
        lowError = error;
      }
    }

    return (low + high) / 2;
  }

  // -------------------------
  // Simulate projectile motion
  // -------------------------

  static _Evaluation? _evaluate(
    double speed,
    double elevation,
    double yaw,
    Point<double> target,
  ) {
    final theta = elevation * pi / 180;
    final phi = yaw * pi / 180;

    double x = robotX;
    double y = robotY;
    double z = launchHeight;

    double vx = speed * cos(theta) * sin(phi);
    double vy = speed * cos(theta) * cos(phi);
    double vz = speed * sin(theta);

    double time = 0;

    bool netChecked = false;

    while (time < maxSimulationTime) {
      final oldX = x;
      final oldY = y;
      final oldZ = z;
      final oldVz = vz;

      final velocity = sqrt(
        vx * vx + vy * vy + vz * vz,
      );

      final ax = -dragFactor * velocity * vx;
      final ay = -dragFactor * velocity * vy;
      final az = -gravity - dragFactor * velocity * vz;

      vx += ax * dt;
      vy += ay * dt;
      vz += az * dt;

      x += vx * dt;
      y += vy * dt;
      z += vz * dt;

      time += dt;

      // Check net crossing.
      if (!netChecked && oldY < netY && y >= netY) {
        final ratio = (netY - oldY) / (y - oldY);

        final netX = oldX + (x - oldX) * ratio;
        final netZ = oldZ + (z - oldZ) * ratio;

        final netHeight = _netHeightAt(netX);

        if (netZ < netHeight + ballRadius) {
          return null;
        }

        netChecked = true;
      }

      // Check target crossing.
      if (oldY < target.y && y >= target.y) {
        if (!netChecked) {
          return null;
        }

        final ratio = (target.y - oldY) / (y - oldY);

        final targetZ =
            oldZ + (z - oldZ) * ratio;

        final targetVz =
            oldVz + (vz - oldVz) * ratio;

        // Target must be reached while descending.
        if (targetVz >= 0) {
          return null;
        }

        return _Evaluation(
          heightError: targetZ - targetHeight,
        );
      }

      // Ball cannot reach target after hitting ground.
      if (z < 0) {
        return null;
      }
    }

    return null;
  }

  // -------------------------
  // Approximate net height
  // -------------------------

  static double _netHeightAt(double x) {
    final distanceFromCenter =
        (x - courtWidth / 2).abs();

    final ratio =
        (distanceFromCenter / (courtWidth / 2))
            .clamp(0.0, 1.0);

    return netCenterHeight +
        (netSideHeight - netCenterHeight) * ratio;
  }
}
