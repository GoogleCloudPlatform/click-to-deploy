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

default['prestashop']['version'] = '9.2.1'
default['prestashop']['download_url'] = 'https://api.prestashop-project.org/assets/prestashop-classic/9.2.1-6.1/prestashop.zip'
default['prestashop']['sha256'] = 'eb9d701e11baa5bf13f7afbd9179ef8653d6a99e50713cbf4ba85b73910c289b'
default['prestashop']['db']['name'] = 'prestashop'

default['prestashop']['temp_packages'] = ['unzip']

default['php83']['distribution'] = 'bookworm'
default['mysql']['apt']['file'] = 'mysql-apt-config_0.8.36-1_all.deb'
default['mysql']['apt']['md5'] = '9698a5d5980c16b79673318330607993'
default['mysql']['apt']['url'] = 'https://repo.mysql.com/mysql-apt-config_0.8.36-1_all.deb'
