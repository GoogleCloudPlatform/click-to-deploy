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

node.override['postgresql']['standalone']['allow_external'] = false

include_recipe 'postgresql::standalone_bookworm'
include_recipe 'nginx::embedded'
include_recipe 'odoo::ospo'

bash 'Install Python3' do
  user 'root'
  code 'apt-get install -y python3'
end

package 'Install packages' do
  package_name node['odoo']['packages']
  action :install
end

# Download PDFKiln, which provides wkhtmltopdf for Odoo's PDF reports
remote_file '/tmp/pdfkiln.deb' do
  source "https://github.com/pdfkiln/pdfkiln/releases/download/#{node['odoo']['pdfkiln']['version']}/pdfkiln_#{node['odoo']['pdfkiln']['version']}-1_amd64.deb"
  checksum node['odoo']['pdfkiln']['sha256']
  action :create
end

bash 'Install PDFKiln' do
  cwd '/tmp'
  user 'root'
  code 'apt-get -y install --no-install-recommends /tmp/pdfkiln.deb'
end

# Download PDFKiln source code
# It is downloaded per license requirements.
git '/usr/src/pdfkiln' do
  repository 'https://github.com/pdfkiln/pdfkiln.git'
  revision node['odoo']['pdfkiln']['version']
  action :checkout
end

# Download ODOO from the official server
remote_file '/tmp/odoo.deb' do
  source "http://nightly.odoo.com/#{node['odoo']['version']}/nightly/deb/odoo_#{node['odoo']['version']}.#{node['odoo']['release']}_all.deb"
  checksum node['odoo']['sha256']
  action :create
end

bash 'Install odoo' do
  cwd '/tmp'
  user 'root'
  code <<-EOH
    dpkg --force-depends -i /tmp/odoo.deb \
    && apt-get -y install -f --no-install-recommends
EOH
end

bash 'Bind odoo on the localhost' do
  user 'root'
  code <<-EOH
    echo "xmlrpc_interface = 127.0.0.1" >> /etc/odoo/odoo.conf
EOH
end

# Download ODOO src from the official server
# It is downloaded per license requirements.
remote_file '/tmp/odoo.tar.xz' do
  source "http://nightly.odoo.com/#{node['odoo']['version']}/nightly/deb/odoo_#{node['odoo']['version']}.#{node['odoo']['release']}.tar.xz"
  checksum node['odoo']['src']['sha256']
  action :create
end

bash 'Extract odoo source code' do
  cwd '/tmp'
  user 'root'
  code <<-EOH
    tar xf /tmp/odoo.tar.xz -C /usr/src
EOH
end

bash 'Install Dependencies' do
  user 'root'
  code <<-EOH
    virtualenv --python=python3 /opt/odoo-env
    source /opt/odoo-env/bin/activate
    pip install #{node['odoo']['pip-packages']}
EOH
end

template '/etc/nginx/sites-available/odoo.conf' do
  source 'default-nginx.erb'
end

bash 'Configure website' do
  user 'root'
  code 'ln -s /etc/nginx/sites-available/odoo.conf /etc/nginx/sites-enabled/odoo.conf'
end

service 'nginx' do
  action [ :reload ]
end

c2d_startup_script 'odoo-setup'
