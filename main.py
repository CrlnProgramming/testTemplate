#!/usr/bin/env python3
"""
Простой тестовый Python скрипт для демонстрации работы в Kubernetes
"""

import os
import time
import logging
import sys
import signal

# Настройка логирования
logging.basicConfig(
    level=os.getenv('LOG_LEVEL', 'INFO'),
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

class SimpleApp:
    def __init__(self):
        self.running = True
        # Обработка сигналов для graceful shutdown
        signal.signal(signal.SIGINT, self.signal_handler)
        signal.signal(signal.SIGTERM, self.signal_handler)
        
    def signal_handler(self, signum, frame):
        """Обработчик сигналов для graceful shutdown"""
        logger.info(f"Received signal {signum}, shutting down...")
        self.running = False
    
    def read_config(self):
        """Чтение конфигурации"""
        config = {
            'app_name': os.getenv('APP_NAME', 'simple-python-app'),
            'sleep_interval': int(os.getenv('SLEEP_INTERVAL', '5')),
            'max_iterations': int(os.getenv('MAX_ITERATIONS', '0')),
            'config_path': os.getenv('CONFIG_PATH', '/etc/config/app.conf')
        }
        
        # Чтение конфигурационного файла если он существует
        if os.path.exists(config['config_path']):
            try:
                with open(config['config_path'], 'r') as f:
                    config_content = f.read()
                logger.info(f"Config file content:\n{config_content}")
            except Exception as e:
                logger.error(f"Error reading config file: {e}")
        
        return config
    
    def health_check(self):
        """Простая проверка здоровья"""
        try:
            # Проверяем доступность важных путей
            important_paths = ['/etc/config', '/app']
            for path in important_paths:
                if os.path.exists(path):
                    logger.debug(f"Path {path} is accessible")
                else:
                    logger.warning(f"Path {path} is not accessible")
            
            return True
        except Exception as e:
            logger.error(f"Health check failed: {e}")
            return False
    
    def process_iteration(self, iteration):
        """Обработка одной итерации"""
        logger.info(f"Iteration {iteration}: Processing...")
        
        # Имитация работы
        time.sleep(1)
        
        # Проверка здоровья
        if not self.health_check():
            logger.error("Health check failed!")
            return False
        
        # Имитация различной логики
        if iteration % 10 == 0:
            logger.info(f"Completed {iteration} iterations")
        
        if iteration % 15 == 0:
            logger.warning(f"Simulating warning at iteration {iteration}")
        
        return True
    
    def run(self):
        """Основной цикл приложения"""
        config = self.read_config()
        
        logger.info("=" * 50)
        logger.info(f"Starting Simple Python Application")
        logger.info(f"App Name: {config['app_name']}")
        logger.info(f"Sleep Interval: {config['sleep_interval']}s")
        logger.info(f"Max Iterations: {config['max_iterations'] if config['max_iterations'] > 0 else 'infinite'}")
        logger.info("=" * 50)
        
        iteration = 0
        
        while self.running:
            iteration += 1
            
            try:
                # Выполняем итерацию
                success = self.process_iteration(iteration)
                if not success:
                    logger.error("Iteration failed, stopping...")
                    break
                
                # Проверяем условие завершения по количеству итераций
                if 0 < config['max_iterations'] <= iteration:
                    logger.info(f"Reached max iterations ({config['max_iterations']}), exiting...")
                    break
                
                # Ждем перед следующей итерацией
                time.sleep(config['sleep_interval'])
                
            except Exception as e:
                logger.error(f"Error in iteration {iteration}: {e}")
                time.sleep(config['sleep_interval'])  # Ждем перед повторной попыткой
        
        logger.info("Application stopped gracefully")

def main():
    """Точка входа в приложение"""
    app = SimpleApp()
    app.run()

if __name__ == '__main__':
    main()