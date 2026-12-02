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

default['moodle']['user'] = 'www-data'
default['moodle']['group'] = 'www-data'
default['moodle']['db']['name'] = 'moodle'
default['moodle']['track'] = '405'
default['moodle']['version'] = '4.5.16'
default['moodle']['sha256'] = '44b77196f6a7a73ad15a329d5669a7fbd9624b6b58b132e4e69ffebc7dcc2031'

default['php83']['distribution'] = 'bookworm'
default['mysql']['apt']['file'] = 'mysql-apt-config_0.8.36-1_all.deb'
default['mysql']['apt']['md5'] = '9698a5d5980c16b79673318330607993'
default['mysql']['apt']['url'] = 'https://repo.mysql.com/mysql-apt-config_0.8.36-1_all.deb'
