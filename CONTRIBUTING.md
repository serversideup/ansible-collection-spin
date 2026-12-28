# Contributing Guidelines
The Spin Ansible Collection is an open-source project that aims to provide a seamless and efficient way to provision and manage servers. This collection is designed to work seamlessly with the Spin command-line tool to automate server setup, configuration, and deployment.

## Preparing a virtual python environment
You can use [`pipx`](https://pipx.pypa.io/stable/) to install `virtualenv` and create a virtual environment.

```bash
pipx install virtualenv
``` 

Create a virtual environment in your home directory:

```bash
virtualenv ~/.py
```

Activate the virtual environment:

```bash
source ~/.py/bin/activate
```

If you want to make the virtual environment available to all users, you can activate it in your `.bashrc` or `.zshrc` file.

```bash
source ~/.py/bin/activate
```

Use the `pip3` command to install Ansible and Molecule, then install the pinned collections:

```bash
pip3 install -r requirements.txt
ansible-galaxy collection install -r requirements.yml --no-deps
```

## Running tests
We use [Molecule](https://molecule.readthedocs.io/en/latest/) to test the role.

```bash
molecule test
```

## Advanced usage
Instead of running `molecule test` to run the tests (which will destroy and recreate the test environment), you can use the following commands to test the role in a container:

```bash
molecule create # Builds the container
molecule converge # Runs the playbook
molecule verify # Runs the tests
molecule destroy # Destroys the container
```

If you want to run a specific operating system, you can use the following command:
```bash
MOLECULE_DISTRO=ubuntu2204 molecule test
MOLECULE_DISTRO=ubuntu2404 molecule test
MOLECULE_DISTRO=ubuntu2604 molecule test
MOLECULE_DISTRO=debian13 molecule test
```

The variable just needs to be a valid image name for `geerlingguy/docker-${MOLECULE_DISTRO}-ansible:latest`.

## Testing the collection
Instead of committing to a branch and testing on another machine, it might be easier to just build the collection and install it locally. This will build and install the collection locally on your machine. Look at the file `dev.sh` to see how this is done.

```bash
bash dev.sh
```

## Updating pinned dependencies
`requirements.yml` pins every collection to a full Git commit SHA. A version number or tag can be pointed at different code later. A commit SHA always means the same code. These pins are what CI tests and what ships in the release bundle.

To update a pin:

1. Find the commit for the new release tag:

    ```bash
    gh api repos/ansible-collections/community.general/commits/14.0.1 --jq .sha
    ```

2. Review what changed on GitHub by comparing the current SHA with the new one: `https://github.com/ansible-collections/community.general/compare/OLD_SHA...NEW_SHA`.
3. Change the SHA and the version comment next to it in `requirements.yml` together.
4. Check the new version's `galaxy.yml` for dependencies. We install with `--no-deps`, so any new dependency needs its own pin.
5. If the major version changed, update the matching range in `galaxy.yml`.
6. Run `molecule test`.

The ranges in `galaxy.yml` only apply to people who install from Ansible Galaxy. They prevent an unexpected major upgrade. They do not verify the downloaded code.

## Cutting a release
The git tag is the single source of truth for the version. Draft a new release on GitHub, create a tag like `v3.0.1` against `main`, and publish it. CI parses the version from the tag, stamps it into `galaxy.yml`, and starts the release once lint, the bundle check, and all Molecule suites pass.

CI attaches three files to the GitHub release: the collection, a bundle that adds its pinned dependencies, and `SHA256SUMS`. Publishing to Ansible Galaxy is the last step. The GitHub release still works if Galaxy is down.

The `version` field in `galaxy.yml` is a `0.0.0` placeholder. Do not edit it by hand.