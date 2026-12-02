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

default['wordpress']['user'] = 'www-data'
default['wordpress']['db']['name'] = 'wordpress'
default['wordpress']['version'] = 'latest'
default['wordpress']['cli']['version'] = '3.0.1'
default['wordpress']['cli']['url'] = "https://github.com/wp-cli/wp-cli/releases/download/v#{default['wordpress']['cli']['version']}/wp-cli-#{default['wordpress']['cli']['version']}.phar"
default['wordpress']['cli']['sha256'] = '9fa301a5a49818abc77f5a0c70656978487cefc53150c1abc3ac2562d733a161'

default['php83']['distribution'] = 'bookworm'
default['mysql']['apt']['file'] = 'mysql-apt-config_0.8.36-1_all.deb'
default['mysql']['apt']['md5'] = '9698a5d5980c16b79673318330607993'
default['mysql']['apt']['url'] = 'https://repo.mysql.com/mysql-apt-config_0.8.36-1_all.deb'
