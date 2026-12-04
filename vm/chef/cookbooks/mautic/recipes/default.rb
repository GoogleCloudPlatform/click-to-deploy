# Copyright 2024 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

require 'json'

include_recipe 'php83'
include_recipe 'php83::module_libapache2'
include_recipe 'php83::module_simplexml'
include_recipe 'php83::module_xmlrpc'
include_recipe 'php83::module_redis'
include_recipe 'php83::module_mysql'
include_recipe 'php83::module_dom'
include_recipe 'php83::module_zip'
include_recipe 'php83::module_intl'
include_recipe 'php83::module_mbstring'
include_recipe 'php83::module_fileinfo'
include_recipe 'mautic::ospo'

include_recipe 'git'
include_recipe 'mysql::version-8.0-embedded'

include_recipe 'apache2'
include_recipe 'apache2::ipv4-listen'
include_recipe 'apache2::mod-rewrite'
include_recipe 'apache2::rm-index'
include_recipe 'apache2::security-config'

package 'Install packages' do
  package_name node['mautic']['packages']
  action :install
end

bash 'php configuration' do
  user 'root'
  code <<-EOH
    sed -i 's/^memory_limit = 128M/memory_limit = 512M/' /etc/php/*/apache2/php.ini
    sed -i 's/^short_open_tag = Off/short_open_tag = On/' /etc/php/*/apache2/php.ini
    sed -i 's/^upload_max_filesize = 2M/upload_max_filesize = 128M/' /etc/php/*/apache2/php.ini
    sed -i 's/^max_execution_time = 30/max_execution_time = 300/' /etc/php/*/apache2/php.ini
    sed -i 's/^;date.timezone =/date.timezone = UTC/' /etc/php/*/apache2/php.ini
    phpenmod imap
  EOH
end

bash 'MySQL configuration' do
  user 'root'
  code 'mysql -u root -e "CREATE DATABASE ${defdb}"'
  environment({
  'defdb' => node['mautic']['db']['name'],
})
end

remote_file '/tmp/mautic.zip' do
  source "https://github.com/mautic/mautic/releases/download/#{node['mautic']['version']}/#{node['mautic']['version']}.zip"
  checksum node['mautic']['sha256']
  action :create
end

remote_file '/tmp/composer.phar' do
  source "https://getcomposer.org/download/#{node['mautic']['composer']['version']}/composer.phar"
  checksum node['mautic']['composer']['sha256']
  owner 'root'
  group 'root'
  mode '0755'
  action :create
end

bash 'install mautic' do
  pins = node['mautic']['composer_pins']
  pinned_packages = pins.keys.join(' ')
  user 'root'
  code <<-EOH
set -euo pipefail
mkdir -p /var/www/html/mautic
unzip -qo /tmp/mautic.zip -d /var/www/html/mautic
rm -f /tmp/mautic.zip

# Run a targeted Composer update for only the pinned CVE-affected packages so
# the remaining upstream-locked production packages stay reproducible across
# builds. Keep Composer plugins enabled (composer/installers maps
# mautic/core-lib to app/), skip scripts, drop dev-only packages-dev metadata,
# and remove orphaned vendored composer.lock files (e.g.,
# vendor/composer/package-versions-deprecated/composer.lock whose uninstalled
# packages-dev references symfony/process 5.0.7 / CVE-2024-51736).
cd /var/www/html/mautic
php -r '
  $c = json_decode(file_get_contents("composer.json"), true, 512, JSON_THROW_ON_ERROR);
  unset($c["require-dev"]);
  $c["repositories"] = array_values(array_filter(
    $c["repositories"] ?? [],
    static fn($r) => ($r["type"] ?? "") !== "git"
  ));
  foreach (json_decode(getenv("COMPOSER_PINS"), true, 512, JSON_THROW_ON_ERROR) as $pkg => $ver) {
    $c["require"][$pkg] = $ver;
  }
  file_put_contents("composer.json", json_encode($c, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . PHP_EOL);
'
COMPOSER_ALLOW_SUPERUSER=1 COMPOSER_MEMORY_LIMIT=-1 \
  php /tmp/composer.phar update #{pinned_packages} \
    --no-interaction --no-dev --no-scripts --optimize-autoloader
find /var/www/html/mautic/vendor -name composer.lock -delete
rm -rf /tmp/composer.phar /root/.cache/composer

chown -R ${user}:${user} /var/www/html/mautic
EOH
  environment({
    'user' => node['mautic']['user'],
    'COMPOSER_PINS' => JSON.generate(pins),
  })
end

template '/etc/apache2/sites-available/000-default.conf' do
  source 'default-apache.erb'
end

template '/etc/cron.d/mautic' do
  source 'mautic-crontab.erb'
  mode '0644'
end

service 'apache2' do
  action :restart
end

# Download licenses/source code for OSPO
git '/usr/src/device-detector' do
  repository 'https://github.com/matomo-org/device-detector.git'
  action :checkout
end

c2d_startup_script 'mautic'
