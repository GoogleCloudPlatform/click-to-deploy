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

default['dreamfactory']['version'] = '7.8.0'
default['dreamfactory']['composer']['version'] = '2.11.3'
default['dreamfactory']['composer']['sha256'] = '04f8b003da4e3a2459056591fbfebd02b4dc3e5adeb158616b90cf55a65113ec'
default['dreamfactory']['db']['name'] = 'dreamfactory'
default['dreamfactory']['packages'] = [
  'git',
  'curl',
  'cron',
  'zip',
  'unzip',
  'ca-certificates',
  'apt-transport-https',
  'lsof',
  'wget',
  'sudo',
  'nginx',
  'libaio1',
]

default['php83']['distribution'] = 'bookworm'
default['nginx']['repo']['distribution'] = 'bookworm'
default['mysql']['apt']['file'] = 'mysql-apt-config_0.8.36-1_all.deb'
default['mysql']['apt']['md5'] = '9698a5d5980c16b79673318330607993'
default['mysql']['apt']['url'] = 'https://repo.mysql.com/mysql-apt-config_0.8.36-1_all.deb'
