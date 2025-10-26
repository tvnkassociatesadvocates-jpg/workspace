/**
 * Legal CRM Workspace Entry Point
 * This file provides utility functions and commands for the monorepo workspace
 */

const { execSync } = require('child_process');
const path = require('path');

const apps = {
    api: path.join(__dirname, 'apps', 'api'),
    web: path.join(__dirname, 'apps', 'web')
};

/**
 * Helper function to execute commands in specific directories
 */
function executeInDirectory(command, directory) {
    execSync(command, {
        cwd: directory,
        stdio: 'inherit'
    });
}

/**
 * Start development servers for both API and web applications
 */
function startDev() {
    console.log('Starting development servers...');

    // Start API server
    const apiProcess = require('child_process').spawn('npm', ['run', 'start:dev'], {
        cwd: apps.api,
        stdio: 'inherit'
    });

    // Start web server
    const webProcess = require('child_process').spawn('npm', ['run', 'dev'], {
        cwd: apps.web,
        stdio: 'inherit'
    });

    // Handle process termination
    process.on('SIGINT', () => {
        apiProcess.kill();
        webProcess.kill();
        process.exit();
    });
}

/**
 * Install dependencies for all applications
 */
function install() {
    console.log('Installing dependencies...');
    executeInDirectory('npm install', __dirname);
    executeInDirectory('npm install', apps.api);
    executeInDirectory('npm install', apps.web);
}

module.exports = {
    startDev,
    install,
    paths: apps
};

// Allow direct execution of common commands
if (require.main === module) {
    const command = process.argv[2];
    switch (command) {
        case 'start':
            startDev();
            break;
        case 'install':
            install();
            break;
        default:
            console.log('Available commands: start, install');
            break;
    }
}