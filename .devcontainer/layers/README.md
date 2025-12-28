# Layer Dockerfiles (Unused)

This directory contains modular Dockerfile layers that are **not currently used** by the main devcontainer build.

## Status

These layer files were created as an alternative modular approach but are not referenced by the main `Dockerfile` in the parent directory. The main `Dockerfile` uses a different multi-stage build structure with conditional layers.

## Files

- `base.Dockerfile` - Base OS and system dependencies layer
- `node.Dockerfile` - Node.js layer via NVM
- `python.Dockerfile` - Python layer (uses apt, not pyenv)
- `ruby.Dockerfile` - Ruby layer via RVM

## Current Implementation

The main `.devcontainer/Dockerfile` uses inline conditional builds:
- `FROM ubuntu:22.04 AS base`
- `FROM base AS node` (conditional)
- `FROM node AS ruby` (conditional)
- `FROM ruby AS python` (conditional)
- `FROM python AS dev` (final)

## Usage Guide

For detailed instructions on how to use these modular Dockerfiles to build a devcontainer, see **[USAGE.md](./USAGE.md)**.

The guide includes:
- Overview of each layer and its dependencies
- Multiple approaches to composing layers
- Example Dockerfiles and devcontainer.json configurations
- Customization options and best practices
- Troubleshooting tips

## Future Use

These layer files are kept for reference and potential future use if a more modular build approach is desired. They can be safely removed if not needed.

