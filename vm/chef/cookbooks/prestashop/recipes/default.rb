# Copyright 2024 Google LLC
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
# Reference: http://doc.prestashop.com/display/PS17/Installing+PrestaShop
# CLI Install: http://doc.prestashop.com/display/PS17/Installing+PrestaShop+using+the+command-line+script

node.override['mysql']['bind_address'] = 'localhost'

include_recipe 'apache2::mod-rewrite'
include_recipe 'apache2::rm-index'
include_recipe 'apache2::security-config'
include_recipe 'mysql::version-8.0-embedded'
include_recipe 'php83'
include_recipe 'php83::module_bcmath'
include_recipe 'php83::module_curl'
include_recipe 'php83::module_dom'
include_recipe 'php83::module_gd'
include_recipe 'php83::module_intl'
include_recipe 'php83::module_libapache2'
include_recipe 'php83::module_mbstring'
include_recipe 'php83::module_mysql'
include_recipe 'php83::module_opcache'
include_recipe 'php83::module_simplexml'
include_recipe 'php83::module_soap'
include_recipe 'php83::module_zip'

package node['prestashop']['temp_packages'] do
  action :install
end

execute 'create prestashop database' do
  command "mysql -u root -e 'CREATE DATABASE #{node['prestashop']['db']['name']}'"
end

remote_file '/tmp/prestashop-release.zip' do
  source node['prestashop']['download_url']
  checksum node['prestashop']['sha256']
  action :create
end

bash 'extract prestashop' do
  user 'root'
  cwd '/tmp'
  code <<-EOH
    set -euo pipefail
    # Unzip prestashop archive
    mkdir -p /tmp/data-ps
    unzip -o -q /tmp/prestashop-release.zip -d /tmp/data-ps
    if [ ! -f /tmp/data-ps/prestashop.zip ]; then
      echo "Expected /tmp/data-ps/prestashop.zip in release archive" >&2
      exit 1
    fi
    unzip -o -q /tmp/data-ps/prestashop.zip -d /var/www/html
    # Remove orphaned module/vendor composer.lock files whose uninstalled
    # packages-dev entries reference vulnerable symfony/process 3.4.x-5.4.24
    # (CVE-2024-51736). Keep root /var/www/html/composer.lock (read by
    # ModuleRepository::getNativeModules and SymfonyRequirements) and all
    # vendor/composer/installed.json files for installed packages.
    find /var/www/html/modules /var/www/html/vendor -name composer.lock -delete
    chown -R www-data:www-data /var/www/html
    rm -rf /tmp/data-ps /tmp/prestashop-release.zip
EOH
end

cookbook_file '/etc/apache2/sites-available/prestashop.conf' do
  source 'prestashop.conf'
end

execute 'enable prestashop.conf' do
  command 'a2ensite prestashop'
end

c2d_startup_script 'prestashop-db-setup' do
  source 'prestashop-db-setup'
  action :cookbook_file
end

c2d_startup_script 'prestashop-install' do
  source 'prestashop-install'
  action :cookbook_file
end

# package node['prestashop']['temp_packages'] do
#   action :purge
# end
