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
The git tag is the single source of truth for the version. Releases are immutable, so their files can't change after publishing. Push the tag first and publish the GitHub release last:

1. Push a tag from an up-to-date `main`:

    ```bash
    git tag v3.0.1
    git push origin v3.0.1
    ```

2. Wait for CI. Once lint, the bundle check, and all Molecule suites pass, it creates a draft release with three files: the collection, a bundle that adds its pinned dependencies, and `SHA256SUMS`. It then publishes the collection to Ansible Galaxy.
3. Open the draft on the [releases page](https://github.com/serversideup/ansible-collection-spin/releases), check that all three files are attached, edit the notes, and publish it.

Don't publish a release from the GitHub UI before CI has attached the files. CI will stop, and that version can't be fixed.

If only the Galaxy step fails, you can still publish the GitHub release. Don't rerun the job, because that builds new files. When Galaxy is back, publish the file from the GitHub release:

```bash
gh release download v3.0.1 --repo serversideup/ansible-collection-spin --pattern 'serversideup-spin-3.0.1.tar.gz'
ansible-galaxy collection publish serversideup-spin-3.0.1.tar.gz --token "$GALAXY_API_KEY"
```

The `version` field in `galaxy.yml` is a `0.0.0` placeholder. Do not edit it by hand.