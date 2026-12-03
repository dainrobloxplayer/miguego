# Development Guidelines

## Technology
- Roblox Studio
- Luau
- Rojo 7
- Git

## Architecture
- Modular architecture.
- Keep server and client responsibilities separated.
- Shared modules must not contain server-only logic.
- Use dependency injection where appropriate.
- Avoid unnecessary coupling.

## Code Quality
- Use strict Luau typing whenever possible.
- Keep modules small and focused.
- Avoid duplicated logic.
- Document public module interfaces.

## Workflow
- All scripts must be maintained as local files.
- Roblox Studio is used for visual development and testing.
- Rojo is the synchronization mechanism.
- Never modify generated files without understanding their purpose.