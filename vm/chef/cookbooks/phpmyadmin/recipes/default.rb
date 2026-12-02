# Copyright 2018 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# Reference: https://docs.phpmyadmin.net/en/latest/setup.html#debian
# Install phpmyadmin Note: on Debian, the config files are placed in /etc/phpmyadmin

# Download phpmyadmin and dependencies to /opt/c2d/downloads/phpmyadmin
# This allows us to install the package even after an apt-get clean

apt_update do
  action :update
end

package 'Install Packages' do
  package_name node['phpmyadmin']['packages']
  action :install
end

remote_file '/tmp/phpmyadmin.zip' do
  version = node['phpmyadmin']['version']
  source "https://files.phpmyadmin.net/phpMyAdmin/#{version}/phpMyAdmin-#{version}-all-languages.zip"
  checksum node['phpmyadmin']['sha256']
  action :create
end

remote_file '/tmp/composer.phar' do
  source "https://getcomposer.org/download/#{node['phpmyadmin']['composer']['version']}/composer.phar"
  checksum node['phpmyadmin']['composer']['sha256']
  owner 'root'
  group 'root'
  mode '0755'
  action :create
end

bash 'Extract phpMyAdmin' do
  version = node['phpmyadmin']['version']
  user 'root'
  cwd '/tmp'
  code <<-EOH
    set -euo pipefail
    rm -rf /tmp/phpmyadmin /opt/c2d/downloads/phpmyadmin
    mkdir -p /opt/c2d/downloads
    unzip -q /tmp/phpmyadmin.zip -d /tmp/phpmyadmin
    test -d "/tmp/phpmyadmin/phpMyAdmin-#{version}-all-languages"
    mv "/tmp/phpmyadmin/phpMyAdmin-#{version}-all-languages" /opt/c2d/downloads/phpmyadmin
    rm -rf /tmp/phpmyadmin /tmp/phpmyadmin.zip

    # Official phpMyAdmin 5.2.3 archives lock dependencies against PHP 7.2.5,
    # bundling twig/twig v3.11.3 (vulnerable to CVE-2026-46633, fixed in 3.26.0).
    # Re-lock production dependencies for PHP 8.3 with pinned twig/twig and drop
    # dev-only metadata from composer.lock.
    cd /opt/c2d/downloads/phpmyadmin
    php -r '
      $c = json_decode(file_get_contents("composer.json"), true, 512, JSON_THROW_ON_ERROR);
      unset($c["require-dev"]);
      $c["repositories"] = array_values(array_filter(
        $c["repositories"] ?? [],
        static fn($r) => ($r["type"] ?? "") !== "github"
      ));
      $c["require"]["twig/twig"] = getenv("TWIG_VERSION");
      file_put_contents("composer.json", json_encode($c, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . PHP_EOL);
    '
    COMPOSER_ALLOW_SUPERUSER=1 COMPOSER_MEMORY_LIMIT=-1 \
      php /tmp/composer.phar update --no-interaction --no-dev --optimize-autoloader
    rm -rf /tmp/composer.phar /root/.cache/composer
EOH
  environment({
    'TWIG_VERSION' => node['phpmyadmin']['twig']['version'],
  })
end

c2d_startup_script 'phpmyadmin-setup'
