# Gemini Development Guidelines

This document provides essential guidelines for AI and human developers working on this NixOS configuration repository.

## Core Principles

- **Concise Documentation**: Keep Markdown files short and focused on essential, actionable information.
- **Code-Driven Truth**: Rely on the Nix code and version control history as the primary source of truth.
- **Tool-Based Exploration**: Use available tools to inspect and understand the codebase directly.

## Interaction
- **Address the user as Willow.**
- **Clarify Intent**: If a request is ambiguous, ask Willow for clarification.
- **Ask for Help**: If you get stuck, don't hesitate to ask Willow for help.

## System Architecture

This repository uses a flake-based NixOS configuration. The structure is organized as follows:

- **`flake.nix`**: The entry point for the entire configuration. It defines the systems, inputs, and outputs of the flake.
- **`hosts/`**: Contains the main configuration for each individual host (e.g., `ivy`, `willow`, `iso`). Each host directory includes a `configuration.nix`, `hardware.nix`, and `default.nix`.
- **`modules/`**: Contains reusable NixOS modules.
    - `common/`: Core system configurations (networking, nix settings, fonts, etc.).
    - `desktop/`: Desktop-specific configurations (Wayland, security, applications).
    - `services/`: System services (SSH, Pipewire, Secrets).
- **`users/`**: Manages user-specific configurations.
    - `system/`: System-level user settings.
    - `willow/`: Home Manager and user-specific modules for Willow, organized by category (ai, editor, terminal, wayland, etc.).
- **`lib/`**: Contains helper functions, such as `mkHost.nix`, to simplify host definitions.
- **`AGENTS.md`**: Contains detailed repository guidelines, coding styles, and project-specific instructions.

## Development Workflow

1.  **Identify the Target**: Determine which host, module, or user configuration needs to be modified.
2.  **Modify the Code**: Make changes to the appropriate `.nix` files.
3.  **Validate**: Run `nix flake check` to ensure the configuration is valid.
4.  **Apply the Configuration**: To apply changes to the local system:
    ```bash
    sudo nixos-rebuild switch --flake .#willow
    ```
    To build without switching:
    ```bash
    nix build .#nixosConfigurations.<host>.config.system.build.toplevel
    ```
5.  **Build ISO**: Use the provided script to build a minimal installation ISO:
    ```bash
    ./build-iso.sh
    ```

## Secrets Management

Secrets are managed using `sops-nix`. 
- **Configuration**: `.sops.yaml` defines the keys and rules.
- **Storage**: Secret files are typically located in `modules/services/secrets/*.yaml`.
- **Editing**: Use the `sops` command to edit secrets safely:
    ```bash
    sops modules/services/secrets/wifi.yaml
    ```
- **Security**: Never commit plaintext secrets.