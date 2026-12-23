# Flutter & Dart Learning Guide for Kotlin Android Developers

A comprehensive guide to help Kotlin Android developers transition to Flutter and Dart development.

## 🎯 Overview

This guide is specifically designed for Android developers with Kotlin experience who want to learn Flutter and Dart. We'll draw parallels between Android/Kotlin concepts and their Flutter/Dart equivalents to accelerate your learning.

## 📚 Table of Contents

1. [Dart for Kotlin Developers](./01-dart-for-kotlin-developers.md)
   - Syntax comparison
   - Language features
   - Collections and data structures
   - Null safety
   - Async programming

2. [Project Structure](./02-project-structure.md)
   - Flutter project anatomy
   - Directory organization
   - Android vs Flutter comparison
   - Configuration files

3. [App Lifecycle](./03-app-lifecycle.md)
   - Widget lifecycle
   - App state lifecycle
   - Comparison with Android Activity/Fragment lifecycle

4. [Flutter UI Components](./04-flutter-ui-components.md)
   - Widget tree concept
   - StatelessWidget vs StatefulWidget
   - Major widgets (Scaffold, Container, Column, Row, etc.)
   - Layout system
   - Material Design vs Cupertino widgets

5. [Popular Libraries & Packages](./05-popular-libraries.md)
   - Essential packages
   - Community favorites
   - Platform-specific integrations

6. [Network Layer](./06-network-layer.md)
   - HTTP clients (dio, http)
   - REST API integration
   - Serialization/Deserialization
   - Error handling
   - Interceptors and middleware

7. [State Management](./07-state-management.md)
   - setState (basic)
   - Provider
   - Riverpod
   - BLoC
   - GetX
   - MobX
   - Comparison matrix and when to use each

8. [Navigation & Routing](./08-navigation-routing.md)
   - Navigator 1.0 vs 2.0
   - Route management
   - Deep linking
   - Comparison with Android Navigation Component

9. [Best Practices & Tips](./09-best-practices.md)
   - Performance optimization
   - Code organization
   - Testing strategies
   - Common pitfalls

10. [Architecture Patterns: Microservices vs Monolith](./10-architecture-patterns.md)
   - Monolithic architecture explained
   - Microservices architecture from scratch
   - Detailed comparison and trade-offs
   - When to use each approach
   - Impact on Flutter development
   - Hybrid approaches
   - [Runnable example: monolith vs microservices](./examples/shop/)

## 🚀 Getting Started

### Prerequisites
- Basic understanding of Kotlin and Android development
- Flutter SDK installed
- IDE setup (Android Studio with Flutter plugin or VS Code)

### Installation
```bash
# Verify Flutter installation
flutter doctor

# Create a new Flutter project
flutter create my_first_app

# Run the app
cd my_first_app
flutter run
```

## 🎓 Learning Path

We recommend following the sections in order, especially if you're new to Flutter:

**Week 1**: Sections 1-3 (Dart basics, project structure, lifecycle)
**Week 2**: Sections 4-5 (UI components, libraries)
**Week 3**: Sections 6-7 (Network layer, state management)
**Week 4**: Sections 8-10 (Navigation, best practices, architecture patterns)

## 📖 How to Use This Guide

Each section contains:
- **Concept Overview**: High-level explanation
- **Kotlin/Android Comparison**: How it relates to what you already know
- **Code Examples**: Practical, working examples
- **Best Practices**: Industry-standard approaches
- **Common Pitfalls**: What to avoid

## 🔗 Additional Resources

- [Official Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Flutter Widget Catalog](https://flutter.dev/docs/development/ui/widgets)
- [Pub.dev - Package Repository](https://pub.dev/)

## 🤝 Contributing

Feel free to contribute to this guide by opening issues or pull requests!

## 📄 License

MIT License - Feel free to use this guide for learning and teaching purposes.

---

**Ready to start?** Begin with [Section 1: Dart for Kotlin Developers](./01-dart-for-kotlin-developers.md)
