#!/bin/bash

###############################################################################
# PyLightning Setup Script
# Automated installation and configuration
###############################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

print_header() {
    echo ""
    echo "=========================================="
    echo "$1"
    echo "=========================================="
    echo ""
}

# Check Python
check_python() {
    print_header "Checking Python Installation"
    
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version)
        print_success "Python installed: $PYTHON_VERSION"
        
        PYTHON_MAJOR=$(python3 -c 'import sys; print(sys.version_info.major)')
        PYTHON_MINOR=$(python3 -c 'import sys; print(sys.version_info.minor)')
        
        if [ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -ge 8 ]; then
            print_success "Python version is compatible (3.8+)"
        else
            print_error "Python 3.8 or higher is required"
            exit 1
        fi
    else
        print_error "Python 3 is not installed"
        exit 1
    fi
}

# Create virtual environment
create_venv() {
    print_header "Creating Virtual Environment"
    
    if [ -d "venv" ]; then
        print_info "Virtual environment already exists"
        read -p "Recreate it? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf venv
            python3 -m venv venv
            print_success "Virtual environment recreated"
        fi
    else
        python3 -m venv venv
        print_success "Virtual environment created"
    fi
}

# Install dependencies
install_dependencies() {
    print_header "Installing Dependencies"
    
    source venv/bin/activate
    
    print_info "Upgrading pip..."
    pip install --upgrade pip
    
    print_info "Installing requirements..."
    pip install -r requirements.txt
    
    print_success "All dependencies installed"
}

# Setup configuration
setup_config() {
    print_header "Setting Up Configuration"
    
    if [ -f "config.ini" ]; then
        print_info "config.ini already exists"
    else
        if [ -f "config.example.ini" ]; then
            cp config.example.ini config.ini
            print_success "config.ini created from template"
            print_info "Please edit config.ini with your settings"
        else
            print_error "config.example.ini not found"
        fi
    fi
}

# Create directories
create_directories() {
    print_header "Creating Directories"
    
    mkdir -p data
    mkdir -p logs
    mkdir -p backups
    
    print_success "Directories created"
}

# Make scripts executable
setup_scripts() {
    print_header "Setting Up Scripts"
    
    chmod +x pylightning-cli
    print_success "Scripts made executable"
}

# Test installation
test_installation() {
    print_header "Testing Installation"
    
    source venv/bin/activate
    
    print_info "Testing imports..."
    
    python3 << EOF
try:
    import bitcoin
    import fastapi
    import sqlalchemy
    import click
    print("✓ All required packages imported successfully")
except ImportError as e:
    print(f"✗ Import error: {e}")
    exit(1)
EOF

    if [ $? -eq 0 ]; then
        print_success "Installation test passed"
    else
        print_error "Installation test failed"
        exit 1
    fi
}

# Display next steps
show_next_steps() {
    print_header "Setup Complete!"
    
    echo "To start using PyLightning:"
    echo ""
    echo "1. Activate the virtual environment:"
    echo "   source venv/bin/activate"
    echo ""
    echo "2. Edit config.ini with your settings:"
    echo "   nano config.ini"
    echo ""
    echo "3. Start the node:"
    echo "   python -m pylightning.node"
    echo ""
    echo "4. Or use the CLI:"
    echo "   ./pylightning-cli --help"
    echo ""
    echo "5. For Docker:"
    echo "   docker build -t pylightning ."
    echo "   docker run -p 9735:9735 -p 8080:8080 pylightning"
    echo ""
    print_success "Ready to Lightning! ⚡"
}

# Main execution
main() {
    echo "╔════════════════════════════════════════╗"
    echo "║      PyLightning Setup Script          ║"
    echo "║  Lightning Network Node Installation   ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    
    check_python
    create_venv
    install_dependencies
    create_directories
    setup_config
    setup_scripts
    test_installation
    show_next_steps
}

main
